# StreamplayForAuras v733 runtime check

**Date:** 2026-12-07
**Device:** `AurasOrbitPreviewTV` Android TV emulator (`emulator-5554`)
**Orbit:** 1.0.0.17 (`com.auras.orbit`)
**Profile:** `LocalRelease`
**Package SHA-256:** `053b2f5862dc526b502dd3cf500b5ee0d05408320e388dda093965eded39d7fd`

## Result

Orbit updated v732 to v733, reloaded the plugin, and preserved the existing profile's saved plugin settings and enablement assignments. `StreamPlay · Home, quick search` remained selected.

The Home screen displayed Movie and Series cards in **Popular Movies**, **Popular TV Shows**, Netflix, Amazon, Disney+, Hulu, Apple TV+, HBO, Paramount+, Peacock, and Turkish Content. The existing Indian Movies, Indian Series, and Pakistani Series rows also populated within their established media-type scopes. Home cards displayed title, poster, media type, year, and rating.

This confirms catalog metadata rendering and the v733 mixed-route fix. It does not confirm playable sources; playback was not attempted. The physical phone was not tested.

## Diagnosis

v731 kept Auras route strings containing both `movie` and `tv` endpoints but used v740's single-endpoint dispatcher. The nine mixed rows therefore did not reach a handler that requested both media types. v733 routes only those existing mixed markers through the paired-page helper; all unmarked requests remain on the official v740 loader. The helper requests the selected Movie/TV page pair, merges up to 40 results, and follows the page counts from both responses.

The v733 build also corrects the verifier-invalid request register window from the failed v732 candidate. Its matching parser, coroutine continuation, default mask, and marker registers are checked in the build record and source rebuild script.

No rail, provider handler, or playback source was added. The upstream v740 provider registry and extractor were retained. Existing saved preferences were preserved, and the approved fresh-profile `StreamPlay-Anime` default remains off.
