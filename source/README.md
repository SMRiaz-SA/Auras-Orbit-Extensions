# StreamplayForAuras source

## Current source: v745

The current source snapshot is `StreamplayForAuras-v745-smali.zip`, based on official Phisher StreamPlay v779 at artifact commit `df22be3649918e410e2bf67869f7edd4ee98584a`.

- Auras package SHA-256: `db0603f128eece7e406d2283cf251f6b0351be9f4168fa6e2dbe6cc4bc971a6c`
- Source archive SHA-256: `b4ff60948d42c55ce2d9f25b32ccc0934c0276f58567d8b30618a8f26f41b730`
- Embedded DEX SHA-256: `b3fc8ff470e4b0948c48d4cb0f7e41bdea76b70b9f80ed0a8edb40fa67c9e988`

From this directory, build the package with PowerShell 7 and Java:

```powershell
pwsh -NoProfile -File .\build-v745.ps1
```

The version-specific script validates the source metadata, assembles the DEX, and builds a CS3 package with exactly `classes.dex` and `manifest.json`. The clean source-archive rebuild, static verifier, and independent audit passed; these checks do not establish runtime behavior. See the [v745 build record](../metadata/v745-build-record.json), [independent audit](../metadata/v745-independent-audit.md), and [runtime test status](../metadata/v745-runtime-test.md).

## Previous source: v744

The immediately preceding v744 source archive, build script, and metadata remain in this directory for provenance and comparison.
