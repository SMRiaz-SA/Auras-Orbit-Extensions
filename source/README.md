# StreamplayForAuras source

The current release includes a reconstructed Smali source snapshot, its assembler and a PowerShell build script. Java and PowerShell are required.

From this directory, run

```powershell
pwsh -NoProfile -File .\build-v740.ps1
```

The script verifies the source metadata and builds the CS3 package. Orbit users can install from the repository URL in the [main README](../README.md).
