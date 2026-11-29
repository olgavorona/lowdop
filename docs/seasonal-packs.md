# Seasonal pack rotation

The active Christmas release replaces Thanksgiving with eight Christmas stories
(74–81), imported from `seasonal/christmas-2026` at `da84ef2`. It retains that
branch's tasks, collection counts, obstacles, fixed difficulty order, three free
stories, and completion behavior. The shelf, deep link, bundled resources,
translations, narration scripts, and seasonal analytics now select Christmas.
Saved Thanksgiving completion IDs remain intact.

Thanksgiving's seven levels, artwork, and 210 recordings are preserved in
`content/seasonal-archives/thanksgiving-2026.tar.gz`, together with the outgoing
manifest, runtime translation dictionaries, and narration scripts. Its adjacent
JSON file records the archive checksum. Source translations and generation
scripts remain available. Inspect the archive before restoring a future season;
merge its relevant entries into current shared files.

Christmas text and recordings are available locally in all ten supported
languages. The 120 recordings for Korean, Arabic, Swedish, Finnish, and Dutch
were generated with explicit authorization using ElevenLabs credits. All nine
localized audio packs were rebuilt and verified against their source files;
publication through GitHub CI/CD remains pending. See
[`christmas-release.md`](christmas-release.md) for checks and remaining work.

## Archived Fall content

Fall 2026 is preserved on the local branch `archive/fall-2026`, commit `b42791d`.
The archive contains six stories (61–66), all 18 difficulty variants, and
90 MP3s: 18 each in English, German, Spanish, Japanese, and Simplified Chinese.
It also retains the translation dictionaries, narration scripts, generation
scripts, and an inventory with SHA-256 hashes. Every archived Fall file was
verified against the working copy before removal.

The active app excludes Fall from its manifest, Xcode resources, bookshelf,
deep-link routing, and audio packs. Fall printables on the website remain
available. Stored completion IDs are retained so progress survives a future
return of the pack.

For next year's release, create a working branch and inspect:

```sh
git show archive/fall-2026:content/fall-archive-notes.md
git show archive/fall-2026:content/fall-archive-inventory.json
```

Restore the inventory's `fall_files` paths from the archive branch, merge only
their translation entries into the current dictionaries, and re-enable the
Fall manifest, resource, shelf, and deep-link entries. The existing recordings
can be reused as long as their narration text is unchanged. Rebuild all four
language packs after restoring those tracks. Avoid replacing current shared
dictionaries or the entire project file with an older archived version.

Archived Thanksgiving translations are maintained in
`content/thanksgiving-localizations.json`. After changing reviewed translations:

```sh
python3 content-generator/export_thanksgiving_localizations.py
python3 content-generator/prepare_localized_audio.py
```

Regenerate only affected narration, for example:

```sh
python3 content-generator/generate_localized_audio.py de --stories 67 --overwrite
python3 scripts/package_localized_audio.py de es ja zh-Hans
```

Load the ElevenLabs API key from secure local configuration before generation.
Packaging is local; uploading packs to App Store Connect and pushing branches
are separate external actions.
