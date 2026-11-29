# Christmas release preparation

The local release replaces Thanksgiving with Christmas from
`seasonal/christmas-2026`, commit `da84ef2`. Shared app files retain the newer
localization, onboarding, tracing, and release work already in the checkout.
No version/build number, App Store metadata, or keywords were changed.

Christmas contains eight stories (74–81) in the branch's original order and
difficulties. The first three remain free. Drawing, collection requirements,
navigation controls, and completion flow retain the app's existing rules.
Thanksgiving is absent from the shelf, deep-link routing, manifest, shipped
artwork, story resources, and audio packs. Its saved progress remains intact.
The outgoing resources are archived as described in
[`seasonal-packs.md`](seasonal-packs.md).

## Language coverage

All ten languages have Christmas text: English, German, Spanish, Japanese,
Simplified Chinese, Korean, Arabic, Swedish, Finnish, and Dutch. The five newer
languages were translated directly from English; the four translations from the
seasonal branch were preserved. Arabic review cards use right-to-left layout.
Release coverage checks also filled older interface gaps, including Arabic
tracing labels and next-maze labels. Native language names, symbol-only format
strings, license attribution, and gameplay identifiers retain their identities.

The registry has 754 active keys, 68 stories, and 206 audio references per
language. Existing and retired key identities are preserved. Full and seasonal
translation snapshots for the five newer languages are under
`content/localization/translations/christmas-2026`. Older Thanksgiving sheets
remain historical records and must not be imported against the Christmas registry.

| Languages | Active text | Active recordings per language | Christmas recordings per language |
| --- | --- | --- | --- |
| English, German, Spanish, Japanese, Simplified Chinese | Complete | 206/206 | 24/24 |
| Korean, Arabic, Swedish, Finnish, Dutch | Complete | 206/206 | 24/24 |

The 120 additional Christmas recordings were generated with explicit user
authorization using the existing ElevenLabs voice and model settings. The 910
previous recordings in those five languages retain their original SHA-256 hashes.
All 1,854 localized recordings pass complete MP3 decoding and 44.1 kHz mono checks;
the 206 English recordings passed the same checks during initial preparation.

All nine non-English archives have been rebuilt under `build/appstore`. Each
contains exactly 206 tracks, and every extracted MP3 matches its validated source
bytes. Generation receipts, audio validation, and package hashes are saved in
`build/christmas-release/narration-generation.json`,
`build/christmas-release/all-localized-audio-validation.json`, and
`build/christmas-release/narration-packages.json`. Local coverage does not establish
the availability of a revised pack on Apple's servers. The packs still need
publication through GitHub CI/CD.

## Local verification

```sh
python3 content-generator/export_language_handoff.py --sync-registry
python3 content-generator/export_language_handoff.py --check-registry
python3 scripts/validate_release_localizations.py --report build/christmas-release/language-coverage.json
python3 content-generator/import_language_handoff.py --locales ko ar sv fi nl --input-dir content/localization/translations/christmas-2026 --validate-only
python3 content-generator/export_christmas_app_chapter.py
```

The text check verifies every registry entry, format placeholders, active script
filenames, and narration consistency with translated stories. Without
`--text-only`, missing audio makes the release check fail. Artwork export checks
all eight routes, reachable collectibles, obstacle bypasses, and source repairs.

Simulator tests run on `Denny Localization QA sv-fi-nl`, using isolated storage
for tests that change progress or preferences. The unit suite covers all ten
Christmas languages, resource order, the free allowance, final completion,
existing drawing rules, archived seasonal exclusion, and saved-progress retention.

Validation passed: 143 unit tests and three selected UI checks (the five newer
language bookshelves, Arabic after onboarding, and Arabic after Settings, with
restart checks). The final unit/Settings results are in
`build/christmas-release/FinalTests.xcresult`; the other two UI results are in
`build/christmas-release/ReleaseTests.xcresult`. That earlier bundle also records
a Settings failure caused by a system rating dialog. The QA launch arguments
now suppress that unrelated prompt; the final Settings rerun passes without any
app behavior change. Exported bookshelf screenshots are under
`build/christmas-release/screenshots`.

Review [`the translated stories and existing narration`](../content/christmas-language-review.html)
or [`the eight English mazes`](../content/christmas-pack-preview.html).
The translation review includes all 216 non-English Christmas recordings.

## Narration regeneration

The approved 120 recordings are complete. Future regeneration sends scripts to
ElevenLabs and uses account credits; obtain authorization for new spending.
Credentials stay in secure local configuration. To regenerate a missing file
for any of `ko`, `ar`, `sv`, `fi`, and `nl`, use:

```sh
python3 content-generator/generate_localized_audio.py ko --stories 74 75 76 77 78 79 80 81 --env-file content-generator/.env
```

Then validate and package all nine locales locally:

```sh
python3 scripts/validate_release_localizations.py
python3 scripts/validate_localized_audio.py de es ja zh-Hans ko ar sv fi nl
python3 scripts/package_localized_audio.py de es ja zh-Hans ko ar sv fi nl
```

## Remaining release work

Choose the release version/build and seasonal store text separately. Push,
audio publication, app upload, and submission require user authorization and the
repository's GitHub CI/CD workflows. This preparation used the approved narration
credits but did not push, upload, submit, or publish the app or its audio packs.
