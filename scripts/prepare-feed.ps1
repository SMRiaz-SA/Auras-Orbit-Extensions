[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string] $OutputPath,
    [string] $PackageDirectory = (Join-Path (Split-Path $PSScriptRoot -Parent) 'publish-input'),
    [string] $MetadataPath = (Join-Path (Split-Path $PSScriptRoot -Parent) 'publish-input\metadata.json')
)

$ErrorActionPreference = 'Stop'

function Get-ZipEntrySha256 {
    param([Parameter(Mandatory = $true)][System.IO.Compression.ZipArchiveEntry] $Entry)

    $EntryStream = $Entry.Open()
    $Sha = [System.Security.Cryptography.SHA256]::Create()
    try {
        [Convert]::ToHexString($Sha.ComputeHash($EntryStream)).ToLowerInvariant()
    } finally {
        $Sha.Dispose()
        $EntryStream.Dispose()
    }
}

if (-not (Test-Path -LiteralPath $PackageDirectory -PathType Container)) {
    throw "Package input directory not found: $PackageDirectory"
}
if (-not (Test-Path -LiteralPath $MetadataPath -PathType Leaf)) {
    throw "Package metadata not found: $MetadataPath"
}

$PackageFiles = @(Get-ChildItem -LiteralPath $PackageDirectory -Filter '*.cs3' -File)
if ($PackageFiles.Count -ne 1) {
    throw "Expected exactly one pinned .cs3 package in '$PackageDirectory'; found $($PackageFiles.Count)."
}

$Metadata = Get-Content -LiteralPath $MetadataPath -Raw | ConvertFrom-Json
foreach ($Field in @('version', 'archive_sha256', 'package_size_bytes', 'dex_sha256', 'manifest_sha256', 'provider_count', 'catalog_rails')) {
    if ($null -eq $Metadata.PSObject.Properties[$Field]) {
        throw "Package metadata is missing the required field '$Field'."
    }
}

$Version = [int]$Metadata.version
$ExpectedHash = ([string]$Metadata.archive_sha256).ToLowerInvariant()
$ExpectedDexHash = ([string]$Metadata.dex_sha256).ToLowerInvariant()
$ExpectedManifestHash = ([string]$Metadata.manifest_sha256).ToLowerInvariant()
$ExpectedSize = [long]$Metadata.package_size_bytes
$ProviderCount = [int]$Metadata.provider_count
$CatalogRails = [int]$Metadata.catalog_rails
if ($Version -lt 1 -or $ExpectedHash -notmatch '^[0-9a-f]{64}$' -or
    $ExpectedDexHash -notmatch '^[0-9a-f]{64}$' -or $ExpectedManifestHash -notmatch '^[0-9a-f]{64}$' -or
    $ExpectedSize -le 0 -or $ProviderCount -le 0 -or $CatalogRails -le 0) {
    throw 'Package metadata contains an invalid version, digest, size, provider count, or catalog rail count.'
}
if ($Version -eq 729 -and ($ProviderCount -ne 75 -or $CatalogRails -ne 15)) {
    throw 'The pinned v729 release record must contain 75 player sources and 15 catalog rails.'
}

$PackagePath = (Resolve-Path -LiteralPath $PackageFiles[0].FullName).Path
$Package = Get-Item -LiteralPath $PackagePath
$ActualHash = (Get-FileHash -LiteralPath $PackagePath -Algorithm SHA256).Hash.ToLowerInvariant()
if ($Package.Length -ne $ExpectedSize) {
    throw "Package size $($Package.Length) does not match metadata size $ExpectedSize."
}
if ($ActualHash -cne $ExpectedHash) {
    throw "Package SHA-256 '$ActualHash' does not match metadata '$ExpectedHash'."
}

Add-Type -AssemblyName System.IO.Compression.FileSystem
$Archive = [System.IO.Compression.ZipFile]::OpenRead($PackagePath)
try {
    $Entries = @($Archive.Entries | ForEach-Object FullName | Sort-Object)
    if (($Entries -join '|') -cne 'classes.dex|manifest.json') {
        throw 'The .cs3 archive must contain exactly classes.dex and manifest.json.'
    }

    $ActualDexHash = Get-ZipEntrySha256 -Entry $Archive.GetEntry('classes.dex')
    $ActualManifestHash = Get-ZipEntrySha256 -Entry $Archive.GetEntry('manifest.json')
    $ManifestEntry = $Archive.GetEntry('manifest.json')
    $Reader = [System.IO.StreamReader]::new($ManifestEntry.Open())
    try {
        $Manifest = $Reader.ReadToEnd() | ConvertFrom-Json
    } finally {
        $Reader.Dispose()
    }
} finally {
    $Archive.Dispose()
}

if ($ActualDexHash -cne $ExpectedDexHash) {
    throw "Embedded DEX SHA-256 '$ActualDexHash' does not match metadata '$ExpectedDexHash'."
}
if ($ActualManifestHash -cne $ExpectedManifestHash) {
    throw "Manifest SHA-256 '$ActualManifestHash' does not match metadata '$ExpectedManifestHash'."
}

if ($Manifest.name -cne 'StreamplayForAuras' -or
    $Manifest.pluginClassName -cne 'com.phisher98.StreamPlayPlugin' -or
    [int]$Manifest.version -ne $Version -or
    $Manifest.requiresResources -ne $false) {
    throw 'The package manifest does not match StreamplayForAuras identity, version, or resource requirements.'
}

$OutputPath = [System.IO.Path]::GetFullPath($OutputPath)
if (Test-Path -LiteralPath $OutputPath) {
    if (@(Get-ChildItem -LiteralPath $OutputPath -Force).Count -gt 0) {
        throw "Feed output directory is not empty: $OutputPath"
    }
} else {
    New-Item -ItemType Directory -Path $OutputPath -Force | Out-Null
}

$RepositoryPackagePath = Join-Path $OutputPath 'StreamplayForAuras.cs3'
Copy-Item -LiteralPath $PackagePath -Destination $RepositoryPackagePath
$CopiedHash = (Get-FileHash -LiteralPath $RepositoryPackagePath -Algorithm SHA256).Hash.ToLowerInvariant()
if ($CopiedHash -cne $ExpectedHash) {
    throw 'The copied feed package digest differs from the pinned input package.'
}

$Plugin = [ordered]@{
    url = 'StreamplayForAuras.cs3'
    status = 1
    version = $Version
    apiVersion = 1
    name = 'StreamplayForAuras'
    internalName = 'StreamplayForAuras'
    authors = @('Phisher98', 'Hexated', 'Auras')
    description = if ($Metadata.count_basis) { "StreamPlay v$($Metadata.upstream_streamplay_version) with Auras home rails." } else { "AURAS adaptation of Phisher98 and Hexated's StreamPlay; $ProviderCount player sources." }
    repositoryUrl = $null
    tvTypes = @()
    language = 'en'
    iconUrl = $null
    fileSize = [long]$Package.Length
    fileHash = "sha256-$ExpectedHash"
}
$PluginList = [object[]]@($Plugin)
$RepositoryDescriptor = [ordered]@{
    name = 'Auras Orbit Extensions'
    description = 'AURAS ORBIT provider packages.'
    manifestVersion = 1
    pluginLists = @('plugins.json')
}

$Utf8NoBom = [System.Text.UTF8Encoding]::new($false)
$PluginJson = ConvertTo-Json -InputObject $PluginList -Depth 8
if (-not $PluginJson.TrimStart().StartsWith('[')) {
    throw 'The generated plugins.json must be a JSON array.'
}
[System.IO.File]::WriteAllText(
    (Join-Path $OutputPath 'plugins.json'),
    ($PluginJson + [Environment]::NewLine),
    $Utf8NoBom)
[System.IO.File]::WriteAllText(
    (Join-Path $OutputPath 'repo.json'),
    ((ConvertTo-Json -InputObject $RepositoryDescriptor -Depth 8) + [Environment]::NewLine),
    $Utf8NoBom)

$OutputItems = @(Get-ChildItem -LiteralPath $OutputPath -Force)
$OutputFiles = @($OutputItems | Where-Object { -not $_.PSIsContainer } | Select-Object -ExpandProperty Name)
if ($OutputItems.Count -ne 3 -or $OutputFiles.Count -ne 3 -or
    $OutputFiles -notcontains 'StreamplayForAuras.cs3' -or
    $OutputFiles -notcontains 'plugins.json' -or
    $OutputFiles -notcontains 'repo.json') {
    throw 'Feed output must contain only StreamplayForAuras.cs3, plugins.json, and repo.json.'
}

"Prepared feed for StreamplayForAuras v$Version ($CatalogRails rails)."
"Package SHA-256: $ExpectedHash"
"Feed output: $OutputPath"
