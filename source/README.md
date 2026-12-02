# StreamplayForAuras v729 source snapshot

[`StreamplayForAuras-v729-smali.zip`](StreamplayForAuras-v729-smali.zip) contains the complete 2,322-class reconstructed Smali tree used for the v729 DEX, its manifest, the pinned Smali 3.0.10 assembler, GPL-3.0 license text, release metadata, and a rebuild script. This is reconstructed Smali, not the original upstream Kotlin source.

## Rebuild

Extract the archive, install Java, then run:

```powershell
pwsh -NoProfile -File .\build-v729.ps1
```

The script checks the assembler SHA-256, assembles the DEX, verifies its SHA-256, and creates a CS3 archive containing exactly `classes.dex` and `manifest.json`. ZIP timestamps can change the rebuilt archive hash; the manifest and embedded DEX hashes are the reproducible checks.

- Package version: 729
- Package SHA-256: `1ca03994c73f9d1fd7bf23abda05eb1b4a6f48f47f0977fac689ef1aaafa2e70`
- Package size: 2,273,385 bytes
- Manifest SHA-256: `b62a6b7fef6721fe6677a118b062f715590a1d3e752d4bec7d3b4ed46b53cadf`
- Embedded DEX SHA-256: `5b1de21c7bca7a0b11e2b02609febf6cfeb3326595265d92f64a33950d21ae4d`
- Source base: Auras v727 plus selected StreamPlay v719 domain-refresh and search-card changes, with the v729 Orbit verifier repair.
- Provider registry: 75 sources; catalog: 15 rails, unchanged from v727.

The previous [`v727 source snapshot`](StreamplayForAuras-v727-smali.zip) remains available for historical rebuilds. Its input and source hashes are retained in the Git history.

## Provenance and license

This AURAS adaptation is based on the StreamPlay v715 package. The release record pins the v727 base and official StreamPlay v719 reference used for the selected refresh. Original StreamPlay work is credited to Phisher98 and Hexated. See the repository's GPL-3.0 license and the upstream [Phisher extensions repository](https://github.com/phisher98/cloudstream-extensions-phisher).
