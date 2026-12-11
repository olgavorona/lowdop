fastlane documentation
----

# Installation

Make sure you have the latest version of the Xcode command line tools installed:

```sh
xcode-select --install
```

For _fastlane_ installation instructions, see [Installing _fastlane_](https://docs.fastlane.tools/#installing-fastlane)

# Available Actions

## iOS

### ios update_promotional_text

```sh
[bundle exec] fastlane ios update_promotional_text
```

Update only promotional text and verify every other listing field is preserved

### ios validate_release

```sh
[bundle exec] fastlane ios validate_release
```

Validate a prepared release package without contacting Apple

### ios build_release

```sh
[bundle exec] fastlane ios build_release
```

Archive and export a signed App Store build locally

### ios prepare_release

```sh
[bundle exec] fastlane ios prepare_release
```

Upload a verified IPA and only release notes/promotional text; hold App Review

### ios upload_build

```sh
[bundle exec] fastlane ios upload_build
```

Build and upload the app binary without submitting it for review

### ios upload_store_listing

```sh
[bundle exec] fastlane ios upload_store_listing
```

Upload prepared App Store promotional text and What's New text

### ios capture_screenshots

```sh
[bundle exec] fastlane ios capture_screenshots
```

Run the UI screenshot suite configured in Snapfile

### ios upload_localized_audio

```sh
[bundle exec] fastlane ios upload_localized_audio
```

Package and upload all nine Apple-hosted narration packs

----

This README.md is auto-generated and will be re-generated every time [_fastlane_](https://fastlane.tools) is run.

More information about _fastlane_ can be found on [fastlane.tools](https://fastlane.tools).

The documentation of _fastlane_ can be found on [docs.fastlane.tools](https://docs.fastlane.tools).
