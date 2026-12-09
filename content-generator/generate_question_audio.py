#!/usr/bin/env python3
"""Generate ElevenLabs question narration tracks for forest stories (41–60)."""

from __future__ import annotations

import json
import os
from pathlib import Path

import requests
from dotenv import load_dotenv

load_dotenv(Path(__file__).parent / ".env")

ROOT = Path(__file__).resolve().parents[1]
LABYRINTHS = ROOT / "LowDopamineLabyrinth" / "LowDopamineLabyrinth" / "Resources" / "Labyrinths"
AUDIO = LABYRINTHS / "audio"

FOREST_STORIES = range(41, 61)


def generate(api_url: str, headers: dict[str, str], text: str, destination: Path) -> None:
    if destination.exists():
        print(f"Skipping {destination.name} (already exists)", flush=True)
        return

    response = requests.post(
        api_url,
        headers=headers,
        json={
            "text": text,
            "model_id": "eleven_turbo_v2_5",
            "voice_settings": {"stability": 0.6, "similarity_boost": 0.75},
        },
        timeout=60,
    )
    response.raise_for_status()
    destination.write_bytes(response.content)
    print(f"Generated {destination.name}", flush=True)


def main() -> None:
    api_key = os.environ.get("ELEVENLABS_API_KEY")
    if not api_key:
        raise SystemExit("ELEVENLABS_API_KEY is not set")

    voice_id = os.environ.get("ELEVENLABS_VOICE_ID", "XB0fDUnXU5powFXDhCwa")
    api_url = f"https://api.elevenlabs.io/v1/text-to-speech/{voice_id}"
    headers = {
        "xi-api-key": api_key,
        "Content-Type": "application/json",
        "Accept": "audio/mpeg",
    }
    AUDIO.mkdir(parents=True, exist_ok=True)

    for story in FOREST_STORIES:
        json_path = LABYRINTHS / f"denny_{story:03d}_easy.json"
        if not json_path.exists():
            print(f"Skipping story {story}: JSON not found", flush=True)
            continue
        labyrinth = json.loads(json_path.read_text())
        question = labyrinth.get("educational_question", "").strip()
        if not question:
            print(f"Skipping story {story}: no question text", flush=True)
            continue
        generate(api_url, headers, question, AUDIO / f"denny_{story:03d}_question.mp3")


if __name__ == "__main__":
    main()
