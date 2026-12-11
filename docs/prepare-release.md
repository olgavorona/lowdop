# Prepare release

When Olga says **prepare release**, perform the workflow below through completion.
This shortcut authorizes the verification, version/build changes, localized release
text, signed packaging, release commit and push, and Fastlane upload described
here. Do not ask again for those actions.
The original request establishing this workflow was made on December 9, 2026.
Tool-enforced sandbox approvals still apply.

Submitting for App Review and releasing publicly require a separate explicit
request. The upload plan must use `submit_for_review: false` and manual release
unless the user has also requested review submission. Website deployments,
unrelated changes, paid narration generation, and new gameplay behavior are
outside this shortcut.

## Review the actual change

1. Inspect `AGENTS.md`, Git status, branch history, the last release report, and
   the existing Fastlane release lanes. Make a short plan.
2. Compare app source with the last uploaded release, using its source commit or
   a saved source fingerprint. A dirty master checkout may contain months of
   previously released work; do not describe all of it as new in this release.
3. Review changed code and new resources for correctness. Fix regressions that
   prevent the requested feature from working as intended. Ask before changing
   gameplay rules, controls, popups, collection requirements, or completion flow.
4. Preserve unrelated work and credentials. Commit an explicit list of release
   paths; do not stage the entire dirty checkout indiscriminately. Check for
   secrets and avoid committing generated build products or temporary reports.
   Keep unreleased seasonal collections on their own branches.

## Verify locally

Use dedicated QA simulators. Tests that change preferences or progress must use
isolated defaults or a dedicated fresh app installation. Disable production
analytics with `-uiTestDisableAnalytics`; unit tests also detect XCTest.

- Run the unit suite and meaningful regression tests for the changed feature.
- Exercise the changed screens on iPhone and iPad, including portrait and
  landscape where supported. Include relevant onboarding, completion,
  navigation, language, and parental-gate checks. Inspect saved screenshots.
- Validate added audio by decoding the entire MP3 and checking its format.
- Run `python3 content-generator/export_language_handoff.py --sync-registry`,
  then `python3 content-generator/export_language_handoff.py --check-registry`
  whenever UI, story, or narration sources change. Preserve every existing and
  retired key identity.
- Run `python3 scripts/validate_release_localizations.py` and the relevant
  Python release-script tests. Do not turn failing coverage checks into warnings.
- The key registry has shared narration references plus `english_only_audio`,
  which binds English question tracks to existing `story.question` keys. These
  English-only recordings are excluded from non-English pack requirements.

Save local evidence under `build/release-YYYY-MM-DD` or the version's release
folder. Record checks, results, remaining limitations, and artifact paths in a
tracked release report.

## Version and App Store copy

Read live App Store Connect state using credentials from secure local config;
never print credential values. Select an unused build number greater than the
latest uploaded build. Keep the app and Background Assets extension versions
and build numbers identical in both Debug and Release configurations.

If the existing marketing version is still editable, keep it and increment the
build. If it is already live, increment the patch version and let Fastlane create the
new editable version with manual release. Refuse to replace a version already
submitted for review, and do not create competing pending versions.

Write `fastlane/release-VERSION.json`, mirroring each locale's text in
`fastlane/metadata/LOCALE/release_notes.txt` and `promotional_text.txt`.

- Cover every existing storefront locale (14 as of version 1.5.8).
- Base What's New on verified changes; state English-only feature scope clearly.
- Preserve the approved promotional text across routine releases unless the user explicitly requests a change. The approved general copy is the "200+ levels" text and its existing translations; do not replace it with release-specific copy by default.
- Translate the English message faithfully. Keep promotional text within 170
  characters and What's New within 4,000.
- Never modify keywords. Preserve descriptions, names, subtitles, screenshots,
  URLs, privacy information, and pricing during this workflow.

## Build and upload with Fastlane

Use Fastlane for all App Store release actions. GitHub is for source control and
pushes; do not use GitHub Actions or GitHub release assets for app uploads unless
the user explicitly requests that workflow. This is the user's December 10,
2026 clarification and takes precedence over earlier GitHub upload notes.

1. Use Fastlane's version/build actions to update the project, then verify the
   app and Background Assets extension have identical values in Debug/Release.
2. Build a signed Release archive and exported IPA with `fastlane ios
   build_release output:/absolute/path/to/export`. Export uses
   `app-store-connect` and disables automatic version/build-number management.
   Reuse an already verified signed IPA when resuming a release with unchanged
   app source; do not rebuild only because an upload needs retrying.
3. Verify signatures, versions, bundle ID, all app languages, required
   resources, and correspondence between the archive and tested source.
4. Prepare a local package directory containing the IPA, `release-VERSION.json`,
   and `release-plan.json`. The plan records exact filenames, IPA/metadata
   SHA-256 checksums, bundle ID, versions, source commit, all storefront locales,
   `submit_for_review: false`, and `release_type: MANUAL`. These are local files,
   not GitHub release assets.
5. Run `fastlane ios validate_release package:/absolute/path/to/package`.
   Validation must pass before any upload.
6. Run `fastlane ios prepare_release package:/absolute/path/to/package
   output:/absolute/path/to/receipt`. Existing App Store credentials are read
   from the ignored `fastlane/.env` and local private-key file. Never print or
   commit credentials.
7. The lane checks the existing version and storefront scope, uses Deliver to
   create the editable version and upload only the supplied What's New and
   promotional text, and uses Pilot to upload the verified IPA and wait for
   Apple processing. It reuses an existing valid build instead of uploading a
   duplicate. No external TestFlight distribution or App Review is requested.
8. The lane selects the exact valid build through Fastlane Spaceship, verifies
   all localized release fields, confirms unchanged keywords/descriptions/URLs,
   and checks manual release and `PREPARE_FOR_SUBMISSION`. It saves a release
   receipt and before/after listing snapshots under the output directory.
9. Independently read back the selected build and all release text. Compare
   names, subtitles, privacy information, and unrelated listing fields with
   the saved baseline. Do not claim upload success before Apple reports `VALID`.
10. Commit and push the explicit app/release changes and completed release
    report. Record the Fastlane invocation, receipt path, build/version IDs,
    processing/submission states, and localized-field count. Preserve unrelated
    checkout changes.

The existing `upload_build`, `upload_store_listing`, and `upload_localized_audio`
lanes remain available for their established tasks. Do not run the legacy
listing lane with a stale hard-coded version or pass the full metadata folder
when the request is limited to release notes and promotional text.

Re-upload narration packs only when their translated contents changed and that
upload is within the user's request. English question tracks are bundled with
the app and do not require new versions of the nine hosted language packs.
