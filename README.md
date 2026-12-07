# Auras Orbit Extensions

Provider packages for AURAS ORBIT, distributed through a CloudStream-compatible repository feed.

## Install StreamplayForAuras

Add the repository in Orbit with the short link:

`https://cutt.ly/aurasrepo`

It redirects to the feed below. The direct feed address is:

`https://raw.githubusercontent.com/SMRiaz-SA/Auras-Orbit-Extensions/builds/repo.json`

The installable package and feed indexes are on the [`builds` branch](https://github.com/SMRiaz-SA/Auras-Orbit-Extensions/tree/builds). The `main` branch contains project documentation, the pinned publication package, corresponding Smali source, and the feed workflow.

## Current package: v733

StreamplayForAuras v733 is built from official Phisher StreamPlay v740. It retains the existing 15 Auras catalog rails and restores mixed Movie/Series catalog dispatch for the eight digital-service rows and Turkish Content. The official v740 provider registry and playback extractor remain intact: 72 provider registrations, with no Auras-added providers, handlers, or playback sources.

- Package SHA-256: `053b2f5862dc526b502dd3cf500b5ee0d05408320e388dda093965eded39d7fd`
- Package size: 2,491,684 bytes
- Embedded DEX SHA-256: `1be041e24de9dc832b05d5083725ff170e5f861c492725bcde87ca29091632b6`
- Manifest SHA-256: `655da2c64c7b048a0e2f13566c8cbe21b8b192af80f9326ca2cd170d09adfa1e`
- Official v740 input SHA-256: `da8e356855a70906bc98c5d2b0b52307fb2abb4ee7ccc44efb47753a0cc7bb71`
- Source snapshot: [`StreamplayForAuras-v733-smali.zip`](source/StreamplayForAuras-v733-smali.zip), a complete reconstructed Smali snapshot with a pinned DEX rebuild script.
- Runtime and static evidence: [v733 runtime report](metadata/v733-runtime-test.md), [v733 build record](metadata/v733-build-record.json), and [source metadata](source/metadata-v733.json).

Orbit 1.0.0.17 installed and enabled v733 on the `AurasOrbitPreviewTV` emulator in the existing `LocalRelease` profile. Home displayed Movie and Series cards in the service rows and Turkish Content. Existing profile selections were preserved; `StreamPlay-Anime` remains off by default for a fresh profile. This check covered catalog metadata only; playback was not tested.

## Previous package: v729

v729 was the prior canonical feed package. It used the selected StreamPlay v719 changes and Auras-added source adapters. Its package, source snapshot, and release records remain in the preceding commit and [`StreamplayForAuras-v729-smali.zip`](source/StreamplayForAuras-v729-smali.zip). The v733 update returns provider and playback-source behavior to the official v740 package while keeping the Auras catalog presentation.

## Upstream credit and source

This is an independent AURAS adaptation of StreamPlay from [Phisher98's CloudStream extensions](https://github.com/phisher98/cloudstream-extensions-phisher). The upstream StreamPlay authors are **Phisher98 and Hexated**; this project is not endorsed by them.

The v733 package is built from the official v740 CS3 artifact. Its Smali snapshot corresponds to the final DEX and includes a rebuild script; it is reconstructed Smali, not the original Kotlin source. The project is licensed under GNU GPL version 3; see [`LICENSE`](LICENSE) and the source snapshot. The upstream repository also identifies its extensions as GPL-3.0-or-later.

## Updating the feed

The project follows the useful split used by Phisher's repository: source and release records stay on `main`, and the installable feed is published to `builds`. Phisher's public repository feed is also served from its [`builds` branch](https://raw.githubusercontent.com/phisher98/cloudstream-extensions-phisher/refs/heads/builds/repo.json).

1. Replace the single `.cs3` package in `publish-input/` and update `publish-input/metadata.json` with its version, hashes, size, provider count, and rail count.
2. Run `scripts/prepare-feed.ps1` to validate the package and prepare the three feed files.
3. Review and push the release inputs, source, and documentation to `main`.
4. From GitHub Actions, manually run **Publish plugin feed** on `main`. It revalidates the package, then fast-forward publishes the package, `repo.json`, and `plugins.json` to `builds` and checks the resulting remote commit.

The publisher runs on the configured self-hosted Windows runner, is manual-dispatch only, and rejects runs from other branches or repositories. It does not run for pull requests. See [`TROUBLESHOOTING.md`](TROUBLESHOOTING.md) for the v724 no-links diagnosis and later verifier repair notes.
