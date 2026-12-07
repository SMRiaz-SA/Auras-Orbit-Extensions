[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)][string] $SmaliRoot,
    [Parameter(Mandatory = $true)][string] $PackagePath,
    [string] $OutputPath = (Join-Path (Split-Path $PSScriptRoot -Parent) 'source\StreamplayForAuras-v733-smali.zip'),
    [string] $MetadataPath = (Join-Path (Split-Path $PSScriptRoot -Parent) 'source\metadata-v733.json'),
    [string] $SmaliJarPath = (Join-Path (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent) 'StreamplayForAuras\tools\smali-3.0.10-fat-release.jar')
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

function Get-EntrySha256([IO.Compression.ZipArchiveEntry] $Entry) {
    $Stream = $Entry.Open()
    $Sha = [Security.Cryptography.SHA256]::Create()
    try { [Convert]::ToHexString($Sha.ComputeHash($Stream)).ToLowerInvariant() }
    finally { $Sha.Dispose(); $Stream.Dispose() }
}

function Get-EntryBytes([IO.Compression.ZipArchiveEntry] $Entry) {
    $Stream = $Entry.Open()
    $Memory = [IO.MemoryStream]::new()
    try { $Stream.CopyTo($Memory); return ,$Memory.ToArray() }
    finally { $Memory.Dispose(); $Stream.Dispose() }
}

$RepositoryRoot = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
$SourceRoot = Join-Path $RepositoryRoot 'source'
$LicensePath = Join-Path $RepositoryRoot 'LICENSE'
$BuildScriptPath = Join-Path $SourceRoot 'build-v733.ps1'
$ExpectedPackageHash = '053b2f5862dc526b502dd3cf500b5ee0d05408320e388dda093965eded39d7fd'
$ExpectedDexHash = '1be041e24de9dc832b05d5083725ff170e5f861c492725bcde87ca29091632b6'
$ExpectedManifestHash = '655da2c64c7b048a0e2f13566c8cbe21b8b192af80f9326ca2cd170d09adfa1e'
$ExpectedSmaliJarHash = '32fa0e88a6c397b3922201adf5f3e534fbaed5a663c71d0c558c3ddce0af844a'

foreach ($Path in @($SmaliRoot, $PackagePath, $SmaliJarPath, $LicensePath, $BuildScriptPath)) {
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf) -and
        -not (Test-Path -LiteralPath $Path -PathType Container)) {
        throw "Required v733 source input is missing: $Path"
    }
}
$SmaliRoot = (Resolve-Path -LiteralPath $SmaliRoot).Path
$PackagePath = (Resolve-Path -LiteralPath $PackagePath).Path
$SmaliJarPath = (Resolve-Path -LiteralPath $SmaliJarPath).Path
$OutputPath = [IO.Path]::GetFullPath($OutputPath)
$MetadataPath = [IO.Path]::GetFullPath($MetadataPath)
$SourcePrefix = [IO.Path]::GetFullPath($SourceRoot).TrimEnd([IO.Path]::DirectorySeparatorChar) + [IO.Path]::DirectorySeparatorChar
if (-not $OutputPath.StartsWith($SourcePrefix, [StringComparison]::OrdinalIgnoreCase) -or
    -not $MetadataPath.StartsWith($SourcePrefix, [StringComparison]::OrdinalIgnoreCase) -or
    (Test-Path -LiteralPath $OutputPath) -or (Test-Path -LiteralPath $MetadataPath)) {
    throw 'Refusing an existing or out-of-source snapshot output path.'
}

$PackageHash = (Get-FileHash -LiteralPath $PackagePath -Algorithm SHA256).Hash.ToLowerInvariant()
if ($PackageHash -cne $ExpectedPackageHash) { throw 'The package does not match the pinned v733 archive hash.' }
$PackageSize = (Get-Item -LiteralPath $PackagePath).Length
$ClassCount = @(Get-ChildItem -LiteralPath $SmaliRoot -Filter '*.smali' -Recurse -File).Count
if ($ClassCount -ne 2615) { throw "Expected 2,615 Smali class files; found $ClassCount." }
$SmaliJarHash = (Get-FileHash -LiteralPath $SmaliJarPath -Algorithm SHA256).Hash.ToLowerInvariant()
if ($SmaliJarHash -cne $ExpectedSmaliJarHash) { throw 'Smali assembler hash does not match the pinned v733 tool.' }

$PackageArchive = [IO.Compression.ZipFile]::OpenRead($PackagePath)
try {
    $Entries = @($PackageArchive.Entries | ForEach-Object FullName | Sort-Object)
    if (($Entries -join '|') -cne 'classes.dex|manifest.json') { throw 'The v733 package must contain exactly classes.dex and manifest.json.' }
    $DexEntry = $PackageArchive.GetEntry('classes.dex')
    $ManifestEntry = $PackageArchive.GetEntry('manifest.json')
    $DexHash = Get-EntrySha256 $DexEntry
    $ManifestHash = Get-EntrySha256 $ManifestEntry
    $ManifestBytes = Get-EntryBytes $ManifestEntry
} finally { $PackageArchive.Dispose() }
if ($DexHash -cne $ExpectedDexHash -or $ManifestHash -cne $ExpectedManifestHash) {
    throw 'The v733 package DEX or manifest hash differs from its pinned value.'
}
$Manifest = [Text.Encoding]::UTF8.GetString($ManifestBytes) | ConvertFrom-Json
if ($Manifest.name -cne 'StreamplayForAuras' -or [int]$Manifest.version -ne 733 -or
    $Manifest.pluginClassName -cne 'com.phisher98.StreamPlayPlugin' -or $Manifest.requiresResources -ne $false) {
    throw 'The package manifest does not identify StreamplayForAuras v733.'
}

$TempParent = [IO.Path]::GetFullPath([IO.Path]::GetTempPath()).TrimEnd([IO.Path]::DirectorySeparatorChar) + [IO.Path]::DirectorySeparatorChar
$StageRoot = [IO.Path]::GetFullPath((Join-Path $TempParent ('auras-v733-source-' + [Guid]::NewGuid().ToString('N'))))
if (-not $StageRoot.StartsWith($TempParent, [StringComparison]::OrdinalIgnoreCase)) { throw 'Source staging path escaped the system temporary directory.' }
New-Item -ItemType Directory -Path $StageRoot | Out-Null

try {
    Copy-Item -LiteralPath $SmaliRoot -Destination (Join-Path $StageRoot 'smali') -Recurse
    New-Item -ItemType Directory -Path (Join-Path $StageRoot 'tools') | Out-Null
    Copy-Item -LiteralPath $SmaliJarPath -Destination (Join-Path $StageRoot 'tools\smali-3.0.10-fat-release.jar')
    Copy-Item -LiteralPath $LicensePath -Destination (Join-Path $StageRoot 'LICENSE')
    Copy-Item -LiteralPath $BuildScriptPath -Destination (Join-Path $StageRoot 'build-v733.ps1')
    [IO.File]::WriteAllBytes((Join-Path $StageRoot 'manifest.json'), $ManifestBytes)

    $Metadata = [ordered]@{
        plugin = 'StreamplayForAuras'
        version = 733
        archive_sha256 = $PackageHash
        package_size_bytes = [long]$PackageSize
        dex_sha256 = $DexHash
        manifest_sha256 = $ManifestHash
        smali_jar_sha256 = $SmaliJarHash
        class_count = $ClassCount
        provider_count = 72
        catalog_rails = 15
        upstream_streamplay_version = 740
        upstream_archive_sha256 = 'da8e356855a70906bc98c5d2b0b52307fb2abb4ee7ccc44efb47753a0cc7bb71'
        source_scope = 'Auras catalog and display customization over official Phisher StreamPlay v740; no Auras-added providers or player-source adapters.'
    }
    $Utf8NoBom = [Text.UTF8Encoding]::new($false)
    $MetadataJson = ConvertTo-Json -InputObject $Metadata -Depth 8
    [IO.File]::WriteAllText((Join-Path $StageRoot 'metadata.json'), ($MetadataJson + [Environment]::NewLine), $Utf8NoBom)

    $SnapshotReadme = @'
# StreamplayForAuras v733 reconstructed Smali source

This archive contains the complete reconstructed Smali tree, exact plugin manifest, pinned Smali 3.0.10 assembler, GPL-3.0 license text, package metadata, and a script that rebuilds the DEX and CS3 archive.

The package is based on official Phisher StreamPlay v740 (input archive SHA-256 `da8e356855a70906bc98c5d2b0b52307fb2abb4ee7ccc44efb47753a0cc7bb71`). The catalog/display adaptation preserves the existing 15 Auras rails; playback providers and extractors follow v740. This reconstructed Smali is not the original upstream Kotlin source.

Run `pwsh -NoProfile -File .\build-v733.ps1` after installing Java. The script checks the Smali assembler, manifest, class count and DEX digest. ZIP timestamps can change the rebuilt package archive digest; use the pinned DEX and manifest hashes in `metadata.json` for reproducibility.

- Package archive SHA-256: `053b2f5862dc526b502dd3cf500b5ee0d05408320e388dda093965eded39d7fd`
- Embedded DEX SHA-256: `1be041e24de9dc832b05d5083725ff170e5f861c492725bcde87ca29091632b6`
- Manifest SHA-256: `655da2c64c7b048a0e2f13566c8cbe21b8b192af80f9326ca2cd170d09adfa1e`
'@
    [IO.File]::WriteAllText((Join-Path $StageRoot 'README.md'), ($SnapshotReadme + [Environment]::NewLine), $Utf8NoBom)

    New-Item -ItemType Directory -Path (Split-Path -Parent $OutputPath) -Force | Out-Null
    [IO.Compression.ZipFile]::CreateFromDirectory($StageRoot, $OutputPath, [IO.Compression.CompressionLevel]::Optimal, $false)
    $SnapshotHash = (Get-FileHash -LiteralPath $OutputPath -Algorithm SHA256).Hash.ToLowerInvariant()
    $SnapshotSize = (Get-Item -LiteralPath $OutputPath).Length
    $Metadata.source_archive = (Split-Path -Leaf $OutputPath)
    $Metadata.source_archive_sha256 = $SnapshotHash
    $Metadata.source_archive_size_bytes = [long]$SnapshotSize
    $MetadataJson = ConvertTo-Json -InputObject $Metadata -Depth 8
    [IO.File]::WriteAllText($MetadataPath, ($MetadataJson + [Environment]::NewLine), $Utf8NoBom)

    "Source archive: $OutputPath"
    "Source archive SHA-256: $SnapshotHash"
    "Source classes: $ClassCount"
    "Embedded package DEX SHA-256: $DexHash"
} finally {
    if ((Test-Path -LiteralPath $StageRoot) -and
        [IO.Path]::GetFullPath($StageRoot).StartsWith($TempParent, [StringComparison]::OrdinalIgnoreCase)) {
        Remove-Item -LiteralPath $StageRoot -Recurse -Force
    }
}
