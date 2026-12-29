# StreamplayForAuras troubleshooting

## Current release: v745

The current prepared package in this checkout is StreamplayForAuras v745, based on official Phisher StreamPlay v779 (artifact commit `df22be3649918e410e2bf67869f7edd4ee98584a`). Its package SHA-256 is `db0603f128eece7e406d2283cf251f6b0351be9f4168fa6e2dbe6cc4bc971a6c`; its embedded DEX SHA-256 is `b3fc8ff470e4b0948c48d4cb0f7e41bdea76b70b9f80ed0a8edb40fa67c9e988`.

Static verification and the independent artifact audit passed. v745 was installed on a TV emulator through the local feed and left disabled. No live catalog, title or episode details, source-resolution, or playback test was performed. The public feed was v744 at installation time.

When installing from the public feed, verify its version and file hash against the matching build record.

## Check a package before troubleshooting

1. Record the Orbit version, device or emulator, active plugin manifest version, and repository URL.
2. Check the manifest identity and version, package archive SHA-256, embedded DEX SHA-256, and the exact file imported into Orbit against that release's build record.
3. Reproduce one title and record whether the catalog, details screen, source list, and player each load. Do not treat plugin acceptance or a loading screen as playback confirmation.
4. Keep logs and observations tied to the plugin version and timestamp. A prior version's exception is not evidence that the current package still fails.

If Provider Toggles crashes or the first exception points to `ProvidersListKt` or `buildProviders`, inspect provider-registry construction before changing provider URLs. A missing registry can prevent all provider callbacks from running.

## Publishing checks

Validate the package against `metadata/v745-build-record.json`. The CS3 archive must contain exactly `classes.dex` and `manifest.json`. Run `scripts/prepare-feed.ps1` to validate the release input and generate exactly `StreamplayForAuras.cs3`, `plugins.json`, and `repo.json`.

After each publication, verify both branch SHAs, the live plugin version and hash, the downloaded package hash, and the repository shortlink. A successful push alone does not verify the feed.
