# StreamplayForAuras troubleshooting

## Current release: v743

v743 is based on official StreamPlay v774. The package and source checks passed, and the public feed hash was verified. Portable Orbit 1.0.0.35 has v743 installed with its profile checkbox off. v743 is not installed on the TV emulator; the local feed catalog displayed it, but catalog visibility is not an installation check. Live rails, title details, link resolution, and playback have not yet been verified for v743. See the [v743 runtime record](metadata/v743-runtime-test.md) and [build record](metadata/v743-build-record.json).

## Historical v724/v727 no-links incident

First check whether StreamPlay built its provider registry. If **Provider Toggles** also crashes, or the first playback exception points to `ProvidersListKt` / `buildProviders`, providers may never have been invoked. Do not begin by replacing website URLs or blaming each provider.

In v724, `ProvidersListKt.providers()` left the Driftly provider ID string in register `v3`, then passed that register as Cno's generated suspend callback `Continuation`. Orbit rejected the type while building the provider list, before link fan-out could reach any source. v727 clears the register to null immediately before constructing that callback. MoverNerds follows and reuses the null value.

## Diagnosis checklist

1. Record the Orbit version, device/emulator, active plugin manifest version, and repository URL.
2. Reproduce one known title and note whether Orbit stays in the player or reports no links.
3. Open Provider Toggles. If it fails too, inspect the first `AndroidRuntime` exception and trace `ProvidersListKt` / `buildProviders` before checking a source website.
4. Confirm the package archive hash, manifest identity/version, and embedded DEX hash against the release record. Check the file that was staged for import, not just the build output.
5. Import an update with the same plugin identity and a higher manifest version. Confirm Orbit shows it active after reload.
6. Reopen Provider Toggles and retry the same title. Confirm a rendered video frame, not merely plugin acceptance or a loading screen.
7. Keep old log entries separated by plugin version and timestamp; a previous build's exception is not evidence that the current build still fails.

One successful title confirms a working playback path, not the health of every source or rail. Record the provider resolver when visible and test other sources separately.

## v728 failed Orbit enablement

Orbit rejected v728 in `StreamPlay.<clinit>()` because the initializer reused a register holding the `apiMutex` object where the mutex factory expected a Boolean argument. v729 keeps the mutex result in a separate register. The v729 candidate passed the independent artifact audit and installed and enabled on Orbit 1.0.0.14 on the TV emulator. The user reports that v729 works well; no specific v729 playback title was supplied. Device logs also showed a non-blocking DEX checksum warning after registration, whose cause remains unknown.

## v731 empty Movie/Series catalog rails

The v731 package restored Auras routes containing both `movie` and `tv` endpoints but kept v740's single-route dispatcher. Netflix through Peacock and Turkish Content therefore did not reach a handler that split and requested both media types. This was a catalog dispatch mismatch, not a missing provider or playback source.

v733 is built from the pinned official Phisher StreamPlay v740 package. It dispatches only the existing mixed-route markers to a helper that fetches the requested Movie and TV page pair, merges up to 40 cards, and follows both page counts. Unmarked routes still use the official v740 loader. The package retains the 15 Auras rails, official provider registry/extractor, saved profile preferences, TMDb card years, and the approved anime default. It adds no Auras provider or player source.

Orbit 1.0.0.17 on the TV emulator showed Movie and Series cards in the service rails and Turkish Content after the v732-to-v733 update; saved profile selections remained. This confirms Home catalog metadata rendering only. Playback was not tested. See the [v733 runtime report](metadata/v733-runtime-test.md) and [build record](metadata/v733-build-record.json).

## Publishing checks

The release input must match its recorded version, size, archive SHA-256, DEX SHA-256, and manifest SHA-256. The CS3 archive must contain exactly `classes.dex` and `manifest.json`. Run `scripts/prepare-feed.ps1` to validate the input and generate exactly `StreamplayForAuras.cs3`, `plugins.json`, and `repo.json`.

For v743, the release and source were pushed to `main`, then the generated feed was committed from a detached worktree of `origin/builds` and pushed without force. Git's changed-file list may omit `repo.json` when its content is unchanged; verify that the full branch tree still contains all three feed files. Check the remote branch SHA, live plugin version and hash, downloaded package hash, and repository shortlink after pushing. The manual **Publish plugin feed** workflow remains available but was not run for v743.
