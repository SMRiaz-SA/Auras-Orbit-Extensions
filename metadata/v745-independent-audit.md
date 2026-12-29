# v745 independent audit

Review date: 29 December 2026 UTC. This was a read-only review of the local v745 candidate against the preserved official StreamPlay v779 input and accepted Auras v744 baseline.

## Result

No actionable issue was found within the reviewed artifact, source, rebase, and static build scope. This review does not establish Android verifier acceptance or runtime compatibility.

## Verified

- The pinned v779 CS3, exact-commit and observed-head feed snapshots, extracted DEX, and manifest match the recorded SHA-256 values. Both feed snapshots identify the same status-1 v779 artifact at 2,592,645 bytes.
- The candidate CS3 contains exactly `classes.dex` and `manifest.json`; package hashes, sizes, and v745 manifest identity match the build record.
- The source archive has 2,730 entries and matches the source tree without missing, extra, duplicate, or content-mismatched entries.
- The canonical package, source archive, and all three stored build outputs match the recorded sizes and hashes.
- The official v779 source has 2,723 classes. The candidate includes every official class plus exactly the three helper classes already present in accepted v744.
- The v777-to-v779 class comparison has 984 changed existing classes, 9 additions, and no removals. The 844 provider, extractor, and source-pattern files are byte-identical to v779.
- Across the nine Auras-customized upstream classes, instruction-level differences are the 24 accepted v744 method ports and the recorded guarded-details helper and field. Other raw method-text differences are trailing blank lines. No provider or playback class was added.
- The stored static evidence reports PASS, with 15 rails, two Indian popularity routes, the year mapping, saved preferences, first-install default, and guarded details behavior checked. No conflicts or provider-source differences are recorded.

## Review limits

At the time of the independent source review, the auditor did not rerun `verify-v745.cjs` because it rewrites `static-evidence.json`, did not rebuild the package, and did not install the candidate. Package and rebuild hashes were independently inspected. The later TV installation is recorded in [`v745-runtime-test.md`](v745-runtime-test.md); it does not establish live catalog, title details, source-resolution, or playback behavior.

## Follow-up verification

On 29 December 2026 UTC, the orchestrator reran `node verify-v745.cjs`; it passed with 2,723 official classes, 2,726 output classes, 844 provider/extractor/source files byte-identical to v779, 15 rails, two Indian popularity routes, one year callsite, and three guarded-details reads. A fresh source-archive build at `build/StreamplayForAuras-v745-final-audit-rebuild-20261229.cs3` produced SHA-256 `db0603f128eece7e406d2283cf251f6b0351be9f4168fa6e2dbe6cc4bc971a6c` and DEX SHA-256 `b3fc8ff470e4b0948c48d4cb0f7e41bdea76b70b9f80ed0a8edb40fa67c9e988`. The canonical package, primary build, two earlier source-archive rebuilds, and this follow-up rebuild have the same package SHA-256 and size (2,619,116 bytes). These follow-up checks were run by the orchestrator; they do not extend the independent auditor's runtime scope.
