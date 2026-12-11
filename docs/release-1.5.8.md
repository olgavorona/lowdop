# App Store release: 1.5.8 build 12

This update adds English question narration after completion of the 20 forest
stories (41–60). The existing answer button, drawing rules, completion buttons,
parental gate, free allowance, and Christmas collection are preserved.

The change was compared with the source fingerprint and GitHub source snapshot
for the live 1.5.7 build 11. The original change consists of three Swift files
and 20 English MP3 recordings. The main checkout also contained previously
released app work that had not yet been committed on master; the release commit
synchronizes the app source with the released Christmas/localization baseline.

## Corrections during verification

- Playback callbacks now verify the identity of the active audio player. Late
  callbacks from a stopped or replaced player cannot start a pending question.
  Failed playback clears its continuation and reports failure accurately.
- Completion narration's initial delay is canceled when its view disappears.
  Leaving the completion screen stops narration; mute is rechecked before
  delayed playback starts. This preserves navigation and mute intent.
- The localization registry explicitly inventories the 20 English-only tracks
  against the existing question key IDs. All 754 active and 156 retired keys
  retain their identities. Non-English packs still require 206 shared tracks.

## Verification

Evidence is saved under `build/release-2026-12-09`.

- The original 143 unit tests passed before corrections. The expanded suite
  includes decoder/resource coverage, successful and failed chaining, stop and
  replacement handling, duplicate callbacks, language eligibility, and real
  completion-to-question audio playback on the simulator.
- Dedicated fresh iPhone 17 Pro and iPad A16 simulators run iOS 26.2. Tests
  disable production analytics and preserve existing installed apps and progress.
- UI checks cover English/Arabic forest and Christmas completion, portrait and
  landscape, return to the bookshelf, English onboarding, and number tracing.
  The iPhone run also checks Korean, Arabic, Swedish, Finnish, and Dutch shelves.
- An existing completion test initially inherited Arabic from the preceding
  localization check while asserting English labels. Its launch now selects
  English explicitly. Landscape captures wait for the screenshot orientation.
- All 20 new MP3 files pass complete decoding and 44.1 kHz mono checks. All ten
  languages pass translation, placeholder, story-script, and audio coverage.
  Both registry sync and registry checks pass.
- All 22 Python upload/review guard tests pass. New version creation requires
  explicit release-plan authorization, rejects competing pending versions and
  older version numbers, and configures manual release.
- The signed Release archive passes strict recursive signature verification.
  The exported IPA contains all ten app languages and 226 bundled MP3s. Every
  bundled MP3 matches its source bytes; both app and extension use 1.5.8 (12).

All 151 unit tests pass on iPhone, and the eight narration tests also pass on
iPad. The five iPhone UI checks and four iPad UI checks pass after the test
isolation/capture corrections. This includes four completion journeys per
device (English/Arabic × forest/Christmas), each in portrait and landscape.
The final 16 completion captures are under `screenshots/iphone-verified` and
`screenshots/ipad-verified`; the inspected layouts keep the question, answer,
and primary action readable and reachable. Local transcription of every new
question agrees with its source, with minor recognition errors in the base ASR
model; transcripts are saved in `question-transcripts.json`.

Result bundles retain the initial test-only failures as evidence. Passing
reruns are `iPhoneCompletionRerun.xcresult`, `iPhoneFinalCompletion.xcresult`
(the exit case), `iPadFinalCompletion.xcresult` (the exit case),
`iPhoneVerifiedCompletion.xcresult`, and `iPadVerifiedCompletion.xcresult`.
The original `iPhoneTests.xcresult` holds the complete passing unit suite and
the other passing UI checks; `iPadTests.xcresult` holds the passing narration,
onboarding, and tracing checks.

## App Store copy and upload

`fastlane/release-1.5.8.json` contains What's New and promotional text for all 14
existing storefront locales, mirrored in `fastlane/metadata`. Promotional text
ranges from 46 to 150 characters and uses the approved "200+ levels" general
copy. What's New states that the new spoken questions are in English and
retains the current Christmas offer. Keywords, descriptions,
names, subtitles, screenshots, privacy information, URLs, and pricing are
preserved.

Version 1.5.7 is already live, so this release increments the marketing version
to 1.5.8 and the build to 12. Fastlane creates the new editable version, uploads the signed package and 28
localized fields, waits for processing, and selects the build. App Review submission is disabled and public release is manual.

The nine translated narration packs are unchanged and need no new upload.
The repeatable workflow is documented in [prepare-release.md](prepare-release.md)
and linked from `AGENTS.md`.

## Fastlane upload verification

Fastlane 2.227.1 completed the release upload using the verified signed IPA.
Deliver created the editable version and updated only the 28 release-text
fields. Pilot uploaded the binary and waited for processing. Fastlane Spaceship
then selected the exact valid build and read back the listing fields.

| Field | Verified value |
| --- | --- |
| Version/build | 1.5.8 (12) |
| Apple processing | `VALID` |
| App Store state | `PREPARE_FOR_SUBMISSION` |
| Public release | `MANUAL` |
| Release-text fields | 28 across 14 storefront locales |
| Build ID | `918c6512-9feb-478f-aa9a-3c36c82010e4` |
| App Store version ID | `20229ba1-7f11-48f9-9e4d-95ca326f9d0e` |

The receipt and before/after snapshots are saved under
`build/appstore/1.5.8-build-12/fastlane-receipt`. A separate read-only verification
of Apple's current state is saved in
`build/release-2026-12-09/upload-verification.json`. It confirms the selected
build, all release text, and unchanged keywords, descriptions, URLs, names,
subtitles, and privacy information. App Review has not been submitted.

`AGENTS.md` and the saved workflow require Fastlane for future app releases.
GitHub is used for source control. The app changes, release metadata, workflow,
and this report are committed and pushed; unrelated pre-existing local changes
remain intact.

## Promotional text restoration

The approved general promotional text was restored for version 1.5.8 in all
14 existing storefront locales through `fastlane ios update_promotional_text`:

> 200+ levels, letter and number tracing, and seasonal adventures for ages 3–6. Play offline, with no ads or subscriptions.

The wording and translations match the earlier 1.5.6 release copy exactly.
Only `promotionalText` was updated. Fastlane read back every locale and
confirmed unchanged What's New, keywords, descriptions, URLs, version state,
release type, and selected build. No build was uploaded or review submitted.
The receipt and before/after snapshots are under
`build/appstore/1.5.8-promo-restore`. The saved preparation workflow preserves
this approved promotional text by default for future releases.
