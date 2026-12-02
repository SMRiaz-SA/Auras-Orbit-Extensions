# StreamplayForAuras troubleshooting

## Every title reports no playable links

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

## Publishing checks

The feed workflow expects one package, matching metadata, and the exact two-entry CS3 archive (`classes.dex` and `manifest.json`). Run `scripts/prepare-feed.ps1` before pushing a package update to `main`; the manual **Publish plugin feed** workflow validates again before advancing `builds`. Never force-push the feed branch.
