# Auras Orbit Extensions

Provider packages for AURAS ORBIT, distributed through a CloudStream-compatible repository feed.

## Install StreamplayForAuras

Add the repository in Orbit with the short link:

`https://cutt.ly/aurasrepo`

It redirects to the feed below. The direct feed address is:

`https://raw.githubusercontent.com/SMRiaz-SA/Auras-Orbit-Extensions/builds/repo.json`

The installable package and feed indexes are on the [`builds` branch](https://github.com/SMRiaz-SA/Auras-Orbit-Extensions/tree/builds). The `main` branch contains project documentation, the pinned publication package, corresponding Smali source, and the feed workflow.

## Current package: v727

StreamplayForAuras v727 contains 75 player sources and 15 home catalog rails. It fixes a provider-registry crash that caused every title to report no playable links: the registry passed a stale provider-ID string where Cno's generated suspend callback required a coroutine `Continuation`. v727 clears that register before constructing the callback. It changes no source, rail, or metadata behavior.

- Package SHA-256: `be855a80410ae70c8fbf675157e78d87399e7c2003518835506d168d8ce1f033`
- Package size: 2,270,305 bytes
- Embedded DEX SHA-256: `d63f52c7d82be774b7ae40c6268fb11b00678da7c679e1df18be6598380b24ae`
- Corresponding source archive SHA-256: `036851be4deef593d1cfcee51cb98ee6ec36a06ea37fd69c627cf0d27524d3d0`

Orbit 1.0.0.14 accepted and enabled v727 on the phone emulator. Provider Toggles opened, and Stranger Things S1 E1 rendered in the player. This verifies one live playback path, not all 75 sources or all 15 rails; a source may be unavailable or return no playable link at any time.

## Upstream credit and source

This is an independent AURAS adaptation of StreamPlay from [Phisher98's CloudStream extensions](https://github.com/phisher98/cloudstream-extensions-phisher). The upstream StreamPlay authors are **Phisher98 and Hexated**; this project is not endorsed by them.

The package is based on the StreamPlay v715 artifact and selectively incorporates upstream source handling and additional source callbacks. The original upstream Kotlin project was not available here. The [`v727 Smali source snapshot`](source/README.md) matches the package's embedded DEX and includes a rebuild script; it is reconstructed Smali, not the original Kotlin source. The project is licensed under GNU GPL version 3; see [`LICENSE`](LICENSE) and the source snapshot. The upstream repository also identifies its extensions as GPL-3.0-or-later.

## Updating the feed

The project follows the useful split used by Phisher's repository: source and release records stay on `main`, and the installable feed is published to `builds`. Phisher's public repository feed is also served from its [`builds` branch](https://raw.githubusercontent.com/phisher98/cloudstream-extensions-phisher/refs/heads/builds/repo.json).

1. Replace the single `.cs3` package in `publish-input/` and update `publish-input/metadata.json` with its version, SHA-256, size, provider count, and rail count.
2. Run `scripts/prepare-feed.ps1` to validate the manifest and prepare the three feed files.
3. Review and push the release inputs and documentation to `main`.
4. From GitHub Actions, manually run **Publish plugin feed** on `main`. It revalidates the package, then fast-forward publishes the package, `repo.json`, and `plugins.json` to `builds` and checks the resulting remote commit.

The publisher runs on the configured self-hosted Windows runner, is manual-dispatch only, and rejects runs from other branches or repositories. It does not run for pull requests. See [`TROUBLESHOOTING.md`](TROUBLESHOOTING.md) for the v724 failure analysis and practical diagnosis steps.
