# StreamplayForAuras v723 source snapshot

This folder contains a reconstructed Smali source snapshot for the v723 package. The archive contains the complete 2,317-class Smali tree used for the packaged DEX, the package manifest, the pinned Smali 3.0.10 assembler, and a rebuild script.

The original Kotlin source for the upstream binary was not available in this workspace. This snapshot is the Smali source used by the local v723 build; it is not the original Kotlin project.

## Rebuild

Extract `StreamplayForAuras-v723-smali.zip`, install Java, then run `pwsh ./build-v723.ps1` from the extracted folder. The script assembles the DEX, checks its SHA-256 against the recorded v723 DEX, and creates a CS3 archive containing `classes.dex` and `manifest.json`.

Expected DEX SHA-256: `a8d8171f4c12d64412e38b2cd393a51d49ca1ac0d3f9242a1fb943db4fa0a307`.

## Provenance and license

StreamplayForAuras is an AURAS adaptation of StreamPlay. The v723 package is based on the accepted AURAS v722 package and selectively incorporates StreamPlay v718 source changes. Original StreamPlay work is credited to Phisher98 and Hexated. See the repository's GPL-3.0 license and the upstream [Phisher extensions repository](https://github.com/phisher98/cloudstream-extensions-phisher).

The published v723 archive SHA-256 is recorded in `../publish-input/metadata.json`. Repacking can produce a different archive SHA because ZIP metadata may vary; the script checks the embedded DEX hash.
