# Auras Orbit Extensions

Provider packages for AURAS ORBIT, distributed through a CloudStream-compatible repository feed.

## Install StreamplayForAuras

Add the repository in Orbit with the short link:

`https://cutt.ly/aurasrepo`

It redirects to the feed below. The direct feed address is:

`https://raw.githubusercontent.com/SMRiaz-SA/Auras-Orbit-Extensions/builds/repo.json`

The installable package and feed indexes are on the [`builds` branch](https://github.com/SMRiaz-SA/Auras-Orbit-Extensions/tree/builds). The `main` branch contains project documentation, the pinned publication package, corresponding Smali source, and the feed workflow.

## Current package: v729

StreamplayForAuras v729 contains 75 player sources and 15 home catalog rails. It incorporates the selected StreamPlay v719 domain-refresh and search-card changes while preserving the Auras source registry, local source adapters, and rails. It also repairs the Orbit verifier failure found when enabling v728 by keeping the `apiMutex` value out of the register used for the Boolean mutex argument.

- Package SHA-256: `1ca03994c73f9d1fd7bf23abda05eb1b4a6f48f47f0977fac689ef1aaafa2e70`
- Package size: 2,273,385 bytes
- Embedded DEX SHA-256: `5b1de21c7bca7a0b11e2b02609febf6cfeb3326595265d92f64a33950d21ae4d`
- Manifest SHA-256: `b62a6b7fef6721fe6677a118b062f715590a1d3e752d4bec7d3b4ed46b53cadf`
- Source snapshot: [`StreamplayForAuras-v729-smali.zip`](source/StreamplayForAuras-v729-smali.zip), with a pinned rebuild script and source metadata.
- Source snapshot SHA-256: `f5259c4a1f0fc978bd1033007621c24c4f371c0de0d8d3b136f5c0cb1fe303cf`

Orbit 1.0.0.14 installed and enabled v729 on the `AurasOrbitPreviewTV` emulator for profile `Settings_QA`. The user reports that v729 works well. A specific v729 playback title or path was not supplied, so this is not an exhaustive playback check. The device log also recorded a non-blocking DEX checksum warning after StreamPlay registered; its cause has not been investigated.

## Upstream credit and source

This is an independent AURAS adaptation of StreamPlay from [Phisher98's CloudStream extensions](https://github.com/phisher98/cloudstream-extensions-phisher). The upstream StreamPlay authors are **Phisher98 and Hexated**; this project is not endorsed by them.

The package is based on the StreamPlay v715 artifact and selectively incorporates upstream source handling, including the v719 refresh. It also contains Auras-specific player-source adapters. The original upstream Kotlin project was not available here. The v729 Smali source snapshot corresponds to the candidate DEX and includes a rebuild script; it is reconstructed Smali, not the original Kotlin source. The project is licensed under GNU GPL version 3; see [`LICENSE`](LICENSE) and the source snapshot. The upstream repository also identifies its extensions as GPL-3.0-or-later.

## Updating the feed

The project follows the useful split used by Phisher's repository: source and release records stay on `main`, and the installable feed is published to `builds`. Phisher's public repository feed is also served from its [`builds` branch](https://raw.githubusercontent.com/phisher98/cloudstream-extensions-phisher/refs/heads/builds/repo.json).

1. Replace the single `.cs3` package in `publish-input/` and update `publish-input/metadata.json` with its version, hashes, size, provider count, and rail count.
2. Run `scripts/prepare-feed.ps1` to validate the package and prepare the three feed files.
3. Review and push the release inputs, source, and documentation to `main`.
4. From GitHub Actions, manually run **Publish plugin feed** on `main`. It revalidates the package, then fast-forward publishes the package, `repo.json`, and `plugins.json` to `builds` and checks the resulting remote commit.

The publisher runs on the configured self-hosted Windows runner, is manual-dispatch only, and rejects runs from other branches or repositories. It does not run for pull requests. See [`TROUBLESHOOTING.md`](TROUBLESHOOTING.md) for the v724 no-links diagnosis and later verifier repair notes.
