#!/usr/bin/env python3
"""Validate active translation keys, narration scripts, and local release audio."""

import argparse
import json
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[1]
APP = ROOT / "LowDopamineLabyrinth/LowDopamineLabyrinth"
AUDIO = ROOT / "content-generator/localized-audio"
# Native language names, symbol-only formats, and license attribution stay literal.
LITERAL_UI = {"Nederlands", "Suomi", "Svenska", "%lld / %lld", "%lld. %@", "🚫 %@"}
PLACEHOLDERS = re.compile(r"%(?:\d+\$)?[-+#0 ]*\d*(?:\.\d+)?(?:ll|l|z|h)?[@diufFeEgGcs]|\\\([^()]*\)")


def read(path):
    return json.loads(path.read_text())


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--report", type=Path)
    parser.add_argument("--text-only", action="store_true", help="Report missing recordings without failing the text checks")
    args = parser.parse_args()
    registry = read(ROOT / "content/localization/keys.json")
    ui = read(APP / "Resources/ui-localizations.json")
    stories = read(APP / "Resources/story-localizations.json")
    catalog = read(APP / "Localizable.xcstrings")["strings"]
    manifest = read(APP / "Resources/Labyrinths/manifest.json")
    levels = {}
    for entry in manifest["labyrinths"]:
        levels.setdefault(entry["story"], read(APP / f"Resources/Labyrinths/{entry['id']}.json"))
    english = {p.name for p in (APP / "Resources/Labyrinths/audio").glob("*.mp3")}
    shared_audio = {row["audio_filename"] for row in registry["keys"] if row["audio_filename"]}
    english_only = {row["filename"] for row in registry.get("english_only_audio", [])}
    assert english == shared_audio | english_only
    english = shared_audio
    language_enum = (APP / "Models/UserPreferences.swift").read_text().split("enum AppLanguage:", 1)[1].split("var id:", 1)[0]
    languages = re.findall(r'case \w+ = "([^"]+)"', language_enum)
    assert len(languages) == len(set(languages)) and "en" in languages
    assert set(languages) - {"en"} == set(stories), "Story dictionaries must cover every supported language"
    report = {"keys": len(registry["keys"]), "stories": len(levels), "narration_tracks_per_language": len(english),
              "english_only_narration_tracks": len(english_only),
              "packs": [pack["id"] for pack in manifest["packs"]],
              "languages": {"en": {"missing_text": [], "missing_audio": [], "extra_audio": [], "script_errors": []}}}
    for locale in languages:
        if locale == "en":
            continue
        scripts = read(AUDIO / f"narration-{locale}.json")
        missing, errors = [], []
        for row in registry["keys"]:
            category, source = row["category"], row["source"]
            if category == "ui":
                value = ui.get(locale, {}).get(source) or catalog.get(source, {}).get("localizations", {}).get(locale, {}).get("stringUnit", {}).get("value")
                if source in LITERAL_UI or source.startswith("KanjiVG ©"):
                    value = value or source
            elif category == "shared.narration":
                value = scripts.get(Path(row["audio_filename"]).stem)
            else:
                value = stories.get(locale, {}).get(category, {}).get(source)
            if not value or not value.strip():
                missing.append(row["key"])
            elif sorted(PLACEHOLDERS.findall(source)) != sorted(PLACEHOLDERS.findall(value)):
                errors.append(f"{row['key']}: placeholder mismatch")
            elif category == "story.item_rule" and value != source:
                errors.append(f"{row['key']}: gameplay identifier changed")
        if {f"{key}.mp3" for key in scripts} != english:
            errors.append("Narration script filenames differ from English")
        for number, level in levels.items():
            for track, field, category in [("instruction", "tts_instruction", "story.narration_instruction"),
                                           ("completion", "completion_message", "story.narration_completion"),
                                           ("answer", "fun_fact", "story.narration_answer")]:
                expected = stories.get(locale, {}).get(category, {}).get(level[field])
                if track == "completion" and level["theme"] in ("christmas", "thanksgiving") and expected:
                    expected += " " + stories[locale]["story.question"].get(level["educational_question"], "")
                if scripts.get(f"denny_{number:03d}_{track}") != expected:
                    errors.append(f"denny_{number:03d}_{track}: script differs from translated story")
        actual = {p.name for p in (AUDIO / locale / "audio").glob("*.mp3")}
        report["languages"][locale] = {"missing_text": missing, "script_errors": errors,
                                          "missing_audio": sorted(english - actual), "extra_audio": sorted(actual - english)}
        print(f"{locale}: {len(missing)} missing translations, {len(errors)} script/placeholder errors; "
              f"{len(english & actual)}/{len(english)} recordings, {len(actual - english)} extra")
    text_ok = all(not row["missing_text"] and not row["script_errors"] for row in report["languages"].values())
    audio_ok = all(not row["missing_audio"] and not row["extra_audio"] for row in report["languages"].values())
    report.update(text_complete=text_ok, audio_complete=audio_ok)
    if args.report:
        args.report.parent.mkdir(parents=True, exist_ok=True)
        args.report.write_text(json.dumps(report, ensure_ascii=False, indent=2) + "\n")
    return 0 if text_ok and (audio_ok or args.text_only) else 1


if __name__ == "__main__":
    raise SystemExit(main())
