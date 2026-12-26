# StreamplayForAuras troubleshooting

## Current release: v744

The current package in this checkout is StreamplayForAuras v744, based on official Phisher StreamPlay v777 (build commit `8651cc53a44965846cb5f4291c5e2da07da94dd3`). Its package SHA-256 is `e649233b6064d10bf6f576c4a5b3d2c50e63cbe7e43bce062bc55f7d279625ac`; its embedded DEX SHA-256 is `fbbb6e2aecf54e970d57ebf74c07b8a799c3c9b81f99c7c5db45904b2234dfd0`.

The static verifier and independent artifact audit passed. They confirm package/source integrity and the recorded Auras customizations; they do not establish Orbit installation compatibility, live catalogs, title details, link resolution, or playback. No runtime test was performed for v744.

When installing from the feed, verify its version and file hash against the v744 build record.

## Check a package before troubleshooting

1. Record the Orbit version, device or emulator, active plugin manifest version, and repository URL.
2. Check the manifest identity and version, package archive SHA-256, embedded DEX SHA-256, and the exact file imported into Orbit against that release's build record.
3. Reproduce one title and record whether the catalog, details screen, source list, and player each load. Do not treat plugin acceptance or a loading screen as playback confirmation.
4. Keep logs and observations tied to the plugin version and timestamp. A prior version's exception is not evidence that the current package still fails.

If Provider Toggles crashes or the first exception points to `ProvidersListKt` or `buildProviders`, inspect provider-registry construction before changing provider URLs. A missing registry can prevent all provider callbacks from running.

## Publishing checks

Validate the package against `metadata/v744-build-record.json`. The CS3 archive must contain exactly `classes.dex` and `manifest.json`. Run `scripts/prepare-feed.ps1` to validate the release input and generate exactly `StreamplayForAuras.cs3`, `plugins.json`, and `repo.json`.

After each publication, verify both branch SHAs, the live plugin version and hash, the downloaded package hash, and the repository shortlink. A successful push alone does not verify the feed.
