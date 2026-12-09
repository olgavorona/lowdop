#!/usr/bin/env python3
"""Build Apple-hosted narration pack archives for supported locales."""

import subprocess
import json
import argparse
import tempfile
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "content-generator" / "localized-audio"
OUTPUT = ROOT / "build" / "appstore"
ENGLISH_AUDIO = ROOT / "LowDopamineLabyrinth" / "LowDopamineLabyrinth" / "Resources" / "Labyrinths" / "audio"


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "languages",
        nargs="*",
        choices=("de", "es", "ja", "zh-Hans", "ko", "ar", "sv", "fi", "nl"),
        help="Locales to package (defaults to all supported locales).",
    )
    parser.add_argument(
        "--use-existing",
        action="store_true",
        help="Use already packaged locale archives in build/appstore.",
    )
    args = parser.parse_args()
    OUTPUT.mkdir(parents=True, exist_ok=True)
    for language in args.languages or ("de", "es", "ja", "zh-Hans", "ko", "ar", "sv", "fi", "nl"):
        manifest = SOURCE / f"Manifest-{language}.json"
        localized_audio = SOURCE / language / "audio"
        archive = OUTPUT / f"audio-{language}.aar"
        registry = json.loads((ROOT / "content/localization/keys.json").read_text())
        expected = {row["audio_filename"] for row in registry["keys"] if row["audio_filename"]}
        english_only = {row["filename"] for row in registry.get("english_only_audio", [])}
        if {path.name for path in ENGLISH_AUDIO.glob("*.mp3")} != expected | english_only:
            raise SystemExit("English narration inventory differs from the saved key registry")
        actual = {path.name for path in localized_audio.glob("*.mp3")}
        missing, extra = sorted(expected - actual), sorted(actual - expected)
        if missing or extra:
            raise SystemExit(
                f"{language} narration files must match the English track set "
                f"({len(expected)} expected, {len(actual)} found); "
                f"missing={missing[:5]}, extra={extra[:5]}"
            )
        definition = json.loads(manifest.read_text(encoding="utf-8"))
        if definition.get("assetPackID") != f"audio-{language}":
            raise SystemExit(f"Unexpected assetPackID in {manifest}")
        if args.use_existing:
            if not archive.is_file():
                raise SystemExit(f"Prebuilt archive is missing: {archive}")
            print(f"Using existing {archive}")
            continue
        with tempfile.TemporaryDirectory(prefix=f"audio-{language}-", dir=OUTPUT) as staging:
            staged_archive = Path(staging) / archive.name
            subprocess.run(
                ["xcrun", "ba-package", "package", str(manifest), "--output-path", str(staged_archive)],
                cwd=SOURCE,
                check=True,
            )
            staged_archive.replace(archive)
        print(f"Created {archive}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
