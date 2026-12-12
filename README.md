# Auras Orbit Extensions

Provider packages for AURAS ORBIT, distributed through a CloudStream-compatible repository feed.

## Install StreamplayForAuras

Add the repository in Orbit with the short link:

`https://cutt.ly/aurasrepo`

It redirects to the feed below. The direct feed address is:

`https://raw.githubusercontent.com/SMRiaz-SA/Auras-Orbit-Extensions/builds/repo.json`

The installable package and feed indexes are on the [`builds` branch](https://github.com/SMRiaz-SA/Auras-Orbit-Extensions/tree/builds). The `main` branch contains project documentation, the pinned publication package, corresponding Smali source, and the feed workflow.

## Current release candidate: v735

StreamplayForAuras v735 is a local adaptation of official Phisher StreamPlay v746. It keeps the 15 Auras rails and card presentation, while the provider registry and playback extractors come from the complete v746 package. No Auras provider, extractor, or playback source was added.

- Pinned publication package: [`StreamplayForAuras-v735.cs3`](publish-input/StreamplayForAuras-v735.cs3), SHA-256 `1ee7bc3bba6c5a0b48c9c99f6fbee751f09c52d3351658b50cc9bb3476b01537`
- Upstream v746 SHA-256: `6d405f1487cc95dc9d0ccebade29637a89fa7111f494ddebe4ebfcd6f74b0751`; the exact artifact is pinned to [Phisher build commit `1e101c94`](https://github.com/phisher98/cloudstream-extensions-phisher/commit/1e101c94ef18c28b79d78dd48e2cd9523898960f).
- REA and static comparison found 467 changed upstream classes and 13 upstream class additions between v745 and v746. The Auras overlay carries 17 reviewed method bodies across four classes and three Auras helper classes; none of those methods changed upstream between v745 and v746.
- The package was installed on the TV emulator and portable Orbit 1.0.0.18 desktop profile. This confirms package import only; catalog behavior and playback have not been tested for v735. See the [v735 installation report](metadata/v735-runtime-test.md), [build record](metadata/v735-build-record.json), and [source metadata](source/metadata-v735.json).

The `main` branch stores the pinned package, source, and release records. The manual **Publish plugin feed** workflow validates the package and publishes the installable feed to `builds`.

## Previous release: v733

v733 was the previous official-provider adaptation, based on Phisher StreamPlay v740. Its installation and catalog findings remain in the [v733 runtime report](metadata/v733-runtime-test.md) and [build record](metadata/v733-build-record.json). Earlier source snapshots have been removed from the current source tree; the [v733 release commit](https://github.com/SMRiaz-SA/Auras-Orbit-Extensions/commit/119226d) retains its package and source archive.
## Earlier Auras source release: v729

v729 used selected StreamPlay v719 updates and Auras-added source adapters. Its historical package and source remain in the [release history](https://github.com/SMRiaz-SA/Auras-Orbit-Extensions/commits/main/). v733 returned provider and playback behavior to official StreamPlay v740; v735 uses the official v746 provider registry and playback code.
## Upstream credit and source

This is an independent AURAS adaptation of StreamPlay from [Phisher98's CloudStream extensions](https://github.com/phisher98/cloudstream-extensions-phisher). The upstream StreamPlay authors are **Phisher98 and Hexated**; this project is not endorsed by them.

The v735 package is built from the official v746 CS3 artifact. Its reconstructed Smali snapshot corresponds to the final DEX and includes a pinned rebuild script; it is not the original Kotlin source. The project is licensed under GNU GPL version 3; see [LICENSE](LICENSE) and the current source snapshot. The upstream repository also identifies its extensions as GPL-3.0-or-later.
## Updating the feed

The project follows the useful split used by Phisher's repository: source and release records stay on `main`, and the installable feed is published to `builds`. Phisher's public repository feed is also served from its [`builds` branch](https://raw.githubusercontent.com/phisher98/cloudstream-extensions-phisher/refs/heads/builds/repo.json).

1. Replace the single `.cs3` package in `publish-input/` and update `publish-input/metadata.json` with its version, hashes, size, provider count, and rail count.
2. Run `scripts/prepare-feed.ps1` to validate the package and prepare the three feed files.
3. Review and push the release inputs, source, and documentation to `main`.
4. From GitHub Actions, manually run **Publish plugin feed** on `main`. It revalidates the package, then fast-forward publishes the package, `repo.json`, and `plugins.json` to `builds` and checks the resulting remote commit.

The publisher runs on the configured self-hosted Windows runner, is manual-dispatch only, and rejects runs from other branches or repositories. It does not run for pull requests. See [`TROUBLESHOOTING.md`](TROUBLESHOOTING.md) for the v724 no-links diagnosis and later verifier repair notes.
