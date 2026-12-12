# StreamplayForAuras source snapshots

## Current release source: v735

[`StreamplayForAuras-v735-smali.zip`](StreamplayForAuras-v735-smali.zip) is the reconstructed Smali snapshot for v735. It uses the exact official Phisher StreamPlay v746 DEX as its base and carries 17 Auras-specific method overlays across four classes plus three Auras helper classes.

Run `pwsh -NoProfile -File .\build-v735.ps1` to rebuild the package. The builder verifies the manifest, pinned Smali 3.0.10 assembler, class count, and embedded DEX SHA-256. Orbit imported the package on the TV emulator and portable 1.0.0.18 desktop profile. Playback and catalog behavior have not been checked for v735.

- Package SHA-256: `1ee7bc3bba6c5a0b48c9c99f6fbee751f09c52d3351658b50cc9bb3476b01537`
- Embedded DEX SHA-256: `97e29a6d187fcd85fe8e9775355b6172145269394a1203ce3697975cd0092d57`
- Official v746 input SHA-256: `6d405f1487cc95dc9d0ccebade29637a89fa7111f494ddebe4ebfcd6f74b0751`
- Source archive SHA-256: see [`metadata-v735.json`](metadata-v735.json)
- Build and REA evidence: see the [v735 build record](../metadata/v735-build-record.json), which pins the upstream artifact and comparison results.

## Historical source snapshots

Snapshots for v723, v727, v729, and v733 were removed from the current tree to keep the published source directory focused on the current release. Their release commits and records remain available through [main branch history](https://github.com/SMRiaz-SA/Auras-Orbit-Extensions/commits/main/).

## Provenance and license

The v735 candidate adapts the official Phisher98/Hexated StreamPlay v746 package. The source archive contains reconstructed Smali, not the original Kotlin source. See the repository GPL-3.0 license and the upstream [Phisher extensions repository](https://github.com/phisher98/cloudstream-extensions-phisher).
