# v745 TV emulator installation record

Date: 29 December 2026 UTC.

## Installation

- Device: TV emulator `emulator-5554` (`sdk_google_atv64_x86_64`), running Auras Orbit 1.0.0.37.
- Route: existing local test repository at `http://127.0.0.1:18767/repo.json`, with the host server bound to `127.0.0.1:18767` and ADB reverse mapping `tcp:18767`.
- The local feed package was verified before serving: 2,619,116 bytes, SHA-256 `db0603f128eece7e406d2283cf251f6b0351be9f4168fa6e2dbe6cc4bc971a6c`.
- Orbit initially retained the previous v743 catalog after the feed's `plugins.json` was serialized as one object. The local index was corrected to the required one-entry JSON array; repository refresh then succeeded and showed StreamplayForAuras v745.
- Orbit prompted about the loopback feed using HTTP and the package being executable code. Installation continued through the app's repository flow. The server recorded requests for `repo.json`, `plugins.json`, and `StreamplayForAuras.cs3`. The public feed was still serving v744 at the time of installation.
- The installed card showed `Installed v745` and SHA-256 prefix `db0603f128ee...`, matching the full verified local package hash. The app said the package remains disabled until explicitly enabled for a profile. It was left disabled.
- The local server was stopped and the ADB reverse mapping was removed after installation. The installed package remains on the emulator; the local repository entry is retained and cannot refresh until the server and mapping are restored.

## Scope and limits

This confirms package installation only. The package remains disabled. No Orbit enablement, live catalog, title/details, source-resolution, or playback test was performed. The public Auras GitHub feed was at v744 when v745 was installed locally.

## Subsequent publication check

After the local installation, v745 was published to [main](https://github.com/SMRiaz-SA/Auras-Orbit-Extensions/commit/dfb80714fcb9c18d82d4ff319196e66c154f39b3) and the [builds feed](https://github.com/SMRiaz-SA/Auras-Orbit-Extensions/commit/feb19cc625a3edcf879a1ec14ac2a81e12611c87). The live index reported v745 with the expected package hash. The downloaded CS3 was 2,619,116 bytes and matched SHA-256 `db0603f128eece7e406d2283cf251f6b0351be9f4168fa6e2dbe6cc4bc971a6c`; `https://cutt.ly/aurasrepo` resolved to the published `builds/repo.json`. This did not add catalog, details, source-resolution, or playback testing.
