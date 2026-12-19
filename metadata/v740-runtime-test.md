# v740 runtime observations

- TV emulator: local repository install succeeded and StreamplayForAuras v740 was active for the profile.
- Portable desktop 1.0.0.31: local repository installation succeeded and v740 was enabled.
- Desktop Indian series details can fail with a read-only latestEpisodes map deserialization error. An isolated reproduction using the installed desktop components produced the same exception. The desktop decoder needs to ignore the derived field when reading responses.
- Playback and complete catalog acceptance remain unverified. Availability depends on providers.
