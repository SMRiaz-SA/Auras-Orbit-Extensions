# StreamplayForAuras source

## Current source: v744

The current source snapshot is `StreamplayForAuras-v744-smali.zip`, based on official Phisher StreamPlay v777 at commit `8651cc53a44965846cb5f4291c5e2da07da94dd3`.

- Auras package SHA-256: `e649233b6064d10bf6f576c4a5b3d2c50e63cbe7e43bce062bc55f7d279625ac`
- Source archive SHA-256: `b9235372835974bd0651efe44fe1d744cf9e98090d467876281cdabf587a8702`
- Embedded DEX SHA-256: `fbbb6e2aecf54e970d57ebf74c07b8a799c3c9b81f99c7c5db45904b2234dfd0`

From this directory, build the package with PowerShell 7 and Java:

```powershell
pwsh -NoProfile -File .\build-v744.ps1
```

The version-specific script validates the source metadata, assembles the DEX, and builds a CS3 package with exactly `classes.dex` and `manifest.json`. The clean source-archive rebuild, static verifier, and independent audit passed; these checks do not establish runtime behavior. See the [v744 build record](../metadata/v744-build-record.json), [independent audit](../metadata/v744-independent-audit.md), and [runtime test status](../metadata/v744-runtime-test.md).

## Previous source: v743

The immediately preceding v743 source archive, build script, and metadata remain in this directory for provenance and comparison.
