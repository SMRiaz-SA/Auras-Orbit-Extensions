# v743 runtime and feed status

## Installation

- Portable Orbit 1.0.0.35: v743 replaced v742 from the local feed. The installed CS3 SHA-256 matches `06201f25b2f7482906c6e93047d39f2acc7fdefb469db59d1d4fea104a13814f`. Orbit logs show one provider facade and 140 extractor facades registered. The profile checkbox is off.
- TV emulator: the local Auras feed was added and its catalog returned the v743 entry. v743 has not been installed on the TV. The earlier note claiming TV installation was incorrect.

## Verification limits

The static package checks and clean source-archive rebuild passed. These results do not establish live catalog results, title or episode details, link resolution, or playback.

The TV's local repository address is `http://127.0.0.1:18767/repo.json`; it is a test feed. The public feed is published on the `builds` branch. A matching package hash in that feed confirms publication integrity, not device installation or playback.
