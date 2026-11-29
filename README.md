# Auras Orbit Extensions

Provider packages for AURAS ORBIT, distributed through a CloudStream-compatible repository feed.

## Install StreamplayForAuras

Add this repository in Orbit with the short link:

`https://cutt.ly/aurasrepo`

It redirects to the feed below. If you prefer to use the feed address directly, add:

`https://raw.githubusercontent.com/SMRiaz-SA/Auras-Orbit-Extensions/builds/repo.json`

The package feed and `.cs3` download are on the [`builds` branch](https://github.com/SMRiaz-SA/Auras-Orbit-Extensions/tree/builds). The default `main` branch contains this project guide, the pinned publication input, source snapshot, and the feed publication workflow.

## Current package

**StreamplayForAuras v723** is the current package. It contains 75 player sources and keeps the existing 15 home catalog rails. The v723 source refresh adds Cno and MoverNerds while retaining the existing sources, catalog, and metadata.

The package passed static build and integrity checks. Orbit's artifact verifier, device installation, enablement, and live playback have not been tested for v723. A source entry in the package does not guarantee that a provider website is available or that a link will play.

## Upstream credit and source

StreamplayForAuras is an AURAS-specific adaptation of StreamPlay from [Phisher98's CloudStream extensions](https://github.com/phisher98/cloudstream-extensions-phisher). The upstream StreamPlay authors are **Phisher98 and Hexated**; this repository is an independent adaptation and is not endorsed by them.

The adaptation starts from the StreamPlay v715 package and selectively ports source handling from v718. Its upstream Kotlin source was not available in this project. The [`source` directory](source/README.md) contains the reconstructed Smali snapshot used for v723; it is not the original Kotlin source. The repository is licensed under GNU GPL version 3; see [`LICENSE`](LICENSE).

This repository follows the useful separation seen in Phisher's feed: project and publication files live on `main`, while the installable package and repository indexes are published on `builds`. The publication workflow here is specific to this project.

## Updating the feed

1. Replace the single `.cs3` package in `publish-input/` and update `publish-input/metadata.json` with its version, SHA-256, and byte size.
2. Review and push that change to `main`.
3. From the Actions tab, run **Publish plugin feed** against `main`. The workflow verifies the package manifest and hash, then fast-forward publishes the package, `repo.json`, and `plugins.json` to `builds`.

The self-hosted Windows job is manual-dispatch only and refuses to publish from any branch other than `main`. It does not run for pull requests.
