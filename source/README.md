# StreamplayForAuras v727 source snapshot

`StreamplayForAuras-v727-smali.zip` contains the complete 2,317-class Smali tree used to assemble the v727 DEX, the v727 manifest, the pinned Smali 3.0.10 assembler, and a rebuild script. The source tree is the corresponding reconstructed source for the published package; it is not the original upstream Kotlin project.

## Rebuild

Extract the archive, install Java, then run:

```powershell
pwsh -NoProfile -File .\build-v727.ps1
```

The script checks the assembler SHA-256, assembles the DEX, verifies its SHA-256, and creates a CS3 archive containing exactly `classes.dex` and `manifest.json`. ZIP timestamps may cause a rebuilt archive hash to differ; the manifest and embedded DEX hashes are the reproducible checks.

- Package version: 727
- Manifest SHA-256: `91920a29da6c3f10fbbb78ca1184f9a13e6c010e36af0b180b5c9d0fd80f2c7b`
- Embedded DEX SHA-256: `d63f52c7d82be774b7ae40c6268fb11b00678da7c679e1df18be6598380b24ae`
- Source change from the v724 base: one register-clear repair in `com.phisher98.ProvidersListKt.providers()`; the full change and reproduction history are in the repository's troubleshooting notes.

## Provenance and license

This AURAS adaptation is based on the StreamPlay v715 package, with selected upstream source handling and local player-source additions. Original StreamPlay work is credited to Phisher98 and Hexated. See the repository's GPL-3.0 license and the upstream [Phisher extensions repository](https://github.com/phisher98/cloudstream-extensions-phisher).
