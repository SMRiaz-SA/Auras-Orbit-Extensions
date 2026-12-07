# StreamplayForAuras source snapshots

## Current snapshot: v733

[`StreamplayForAuras-v733-smali.zip`](StreamplayForAuras-v733-smali.zip) contains the complete 2,615-class reconstructed Smali tree used for the v733 DEX, its exact manifest, the pinned Smali 3.0.10 assembler, GPL-3.0 license text, metadata, and a rebuild script. This is reconstructed Smali, not the original upstream Kotlin source.

Extract the archive, install Java, then run:

```powershell
pwsh -NoProfile -File .\build-v733.ps1
```

The script verifies the assembler, manifest, class count, and embedded DEX SHA-256, then creates a CS3 containing exactly `classes.dex` and `manifest.json`. ZIP timestamps can change the rebuilt archive hash; the manifest and DEX hashes are the reproducible checks.

- Package version: 733
- Package SHA-256: `053b2f5862dc526b502dd3cf500b5ee0d05408320e388dda093965eded39d7fd`
- Package size: 2,491,684 bytes
- Manifest SHA-256: `655da2c64c7b048a0e2f13566c8cbe21b8b192af80f9326ca2cd170d09adfa1e`
- Embedded DEX SHA-256: `1be041e24de9dc832b05d5083725ff170e5f861c492725bcde87ca29091632b6`
- Source archive SHA-256: see [`metadata-v733.json`](metadata-v733.json)
- Upstream input: official Phisher StreamPlay v740, archive SHA-256 `da8e356855a70906bc98c5d2b0b52307fb2abb4ee7ccc44efb47753a0cc7bb71`
- Catalog: the 15 existing Auras rails, with Movie/Series dispatch repaired for the eight digital-service rows and Turkish Content
- Providers: 72 registrations from the official v740 package; no Auras-added provider handlers or player sources

The [build record](../metadata/v733-build-record.json) and [runtime report](../metadata/v733-runtime-test.md) contain the verification scope and limits.

## Historical snapshot: v729

[`StreamplayForAuras-v729-smali.zip`](StreamplayForAuras-v729-smali.zip) and its build script preserve the prior source line and its selected v719 refreshes. The v729 snapshot contains 2,322 classes and its own manifest and metadata. It is retained for historical reconstruction; v733 is the current release source.

## Provenance and license

The v733 candidate is an AURAS presentation adaptation of Phisher98 and Hexated's StreamPlay v740. The helper and route design retain provenance to the earlier Auras v729 package as recorded in the build record. See the repository's GPL-3.0 license and the upstream [Phisher extensions repository](https://github.com/phisher98/cloudstream-extensions-phisher).
