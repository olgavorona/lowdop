# Prepare release

When Olga says **prepare release**, perform the workflow below through completion.
This shortcut authorizes the verification, version/build changes, localized release
text, signed packaging, release commit and push, private GitHub staging release,
and GitHub Actions upload described here. Do not ask again for those actions.
The original request establishing this workflow was made on December 9, 2026.
Tool-enforced sandbox approvals still apply.

Submitting for App Review and releasing publicly require a separate explicit
request. The upload plan must use `submit_for_review: false` and manual release
unless the user has also requested review submission. Website deployments,
unrelated changes, paid narration generation, and new gameplay behavior are
outside this shortcut.

## Review the actual change

1. Inspect `AGENTS.md`, Git status, branch history, the last release report, and
   the existing GitHub release workflows. Make a short plan.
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
build. If it is already live, increment the patch version and let CI create the
new editable version with manual release. Refuse to replace a version already
submitted for review, and do not create competing pending versions.

Write `fastlane/release-VERSION.json`, mirroring each locale's text in
`fastlane/metadata/LOCALE/release_notes.txt` and `promotional_text.txt`.

- Cover every existing storefront locale (14 as of version 1.5.8).
- Base What's New on verified changes; state English-only feature scope clearly.
- Translate the English message faithfully. Keep promotional text within 170
  characters and What's New within 4,000.
- Never modify keywords. Preserve descriptions, names, subtitles, screenshots,
  URLs, privacy information, and pricing during this workflow.

## Package and upload through CI/CD

1. Archive a signed Release build locally with Xcode. Export with
   `method: app-store-connect`, `destination: export`, and
   `manageAppVersionAndBuildNumber: false`. A local archive/export is preparation;
   the actual App Store upload runs in GitHub Actions.
2. Verify signatures, app/extension versions, bundle ID, localization coverage,
   required resources, and that the archived source matches the tested source.
3. Commit the reviewed app source, tests, registry/tooling updates, metadata, and
   release documentation. Push the requested release changes to the app repo.
4. Stage the IPA, `release-VERSION.json`, and `release-plan.json` in a **private
   draft** GitHub release named `appstore-VERSION-build-NUMBER`. The plan binds
   SHA-256 checksums for the IPA and metadata, the exact source commit, bundle
   ID, versions, all storefront locales, and explicit review/public-release
   settings. Set `create_app_store_version: true` only when a new version is
   needed and authorized by this workflow.
5. Run `.github/workflows/publish-appstore-build.yml` at the exact pushed source
   commit using its `release_tag` input. An isolated `ci/appstore-*` branch may
   also trigger the upload when its workflow file changes; stage the package
   before pushing a branch that auto-triggers it.
   The upload job uses the standard `macos-15-intel` runner because ARM runner
   allocation failed during the December 2026 release. It uploads an existing
   signed IPA, so it does not require the build Mac's architecture. Recheck the
   supported labels before changing this runner when GitHub retires an image.
6. CI validates the package, checks release/review guards, uploads the binary
   and localized release text, waits for Apple's `VALID` processing state, and
   selects the build for the editable App Store version. It compares unrelated
   listing fields before and after. Do not use the legacy direct-upload Fastlane
   lanes to bypass this workflow.
7. Download the CI receipt and independently read back the selected build and
   all release text. Check keywords and other listing fields against the saved
   baseline. Handle retries by checking existing builds first.
8. Update the release report with the commit, CI run link, Apple processing and
   submission states, selected build, and count of verified localized fields.
   Push the report and give a concise final status with the runbook link.

Re-upload narration packs only when their translated contents changed and that
upload is within the user's request. English question tracks are bundled with
the app and do not require new versions of the nine hosted language packs.
