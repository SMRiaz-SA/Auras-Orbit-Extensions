[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)][string] $SmaliRoot,
    [Parameter(Mandatory = $true)][string] $DexPath,
    [Parameter(Mandatory = $true)][string] $PackagePath,
    [string] $OutputPath = (Join-Path (Split-Path $PSScriptRoot -Parent) 'source\StreamplayForAuras-v727-smali.zip')
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression.FileSystem

$RepositoryRoot = Split-Path $PSScriptRoot -Parent
$SourceRoot = Join-Path $RepositoryRoot 'source'
$ExistingSourceArchive = Join-Path $SourceRoot 'StreamplayForAuras-v723-smali.zip'
$RebuildScript = Join-Path $SourceRoot 'build-v727.ps1'
$SourceReadme = Join-Path $SourceRoot 'README.md'
$MetadataPath = Join-Path $SourceRoot 'metadata.json'

foreach ($RequiredPath in @($SmaliRoot, $DexPath, $PackagePath, $ExistingSourceArchive, $RebuildScript, $SourceReadme)) {
    if (-not (Test-Path -LiteralPath $RequiredPath)) { throw "Required v727 source input is missing: $RequiredPath" }
}

$DexHash = (Get-FileHash -LiteralPath $DexPath -Algorithm SHA256).Hash.ToLowerInvariant()
$PackageHash = (Get-FileHash -LiteralPath $PackagePath -Algorithm SHA256).Hash.ToLowerInvariant()
$PackageSize = (Get-Item -LiteralPath $PackagePath).Length
if ($DexHash -cne 'd63f52c7d82be774b7ae40c6268fb11b00678da7c679e1df18be6598380b24ae' -or
    $PackageHash -cne 'be855a80410ae70c8fbf675157e78d87399e7c2003518835506d168d8ce1f033' -or
    $PackageSize -ne 2270305) {
    throw 'The source inputs do not match the reviewed v727 DEX and package.'
}

$OutputPath = [IO.Path]::GetFullPath($OutputPath)
$SourcePrefix = [IO.Path]::GetFullPath($SourceRoot).TrimEnd([IO.Path]::DirectorySeparatorChar) + [IO.Path]::DirectorySeparatorChar
if (-not $OutputPath.StartsWith($SourcePrefix, [StringComparison]::OrdinalIgnoreCase) -or (Test-Path -LiteralPath $OutputPath)) {
    throw "Refusing an unexpected or existing source archive output: $OutputPath"
}

$SourceZip = [IO.Compression.ZipFile]::OpenRead($ExistingSourceArchive)
$StageRoot = Join-Path ([IO.Path]::GetTempPath()) ("auras-v727-source-" + [Guid]::NewGuid().ToString('N'))
try {
    New-Item -ItemType Directory -Path $StageRoot | Out-Null
    Copy-Item -LiteralPath $SmaliRoot -Destination (Join-Path $StageRoot 'smali') -Recurse

    foreach ($EntryName in @('tools/smali-3.0.10-fat-release.jar', 'LICENSE')) {
        $Entry = $SourceZip.GetEntry($EntryName)
        if ($null -eq $Entry) { throw "The pinned v723 snapshot is missing $EntryName." }
        $Destination = Join-Path $StageRoot $EntryName
        New-Item -ItemType Directory -Path (Split-Path $Destination -Parent) -Force | Out-Null
        [IO.Compression.ZipFileExtensions]::ExtractToFile($Entry, $Destination, $false)
    }

    $PackageArchive = [IO.Compression.ZipFile]::OpenRead($PackagePath)
    try {
        $ManifestEntry = $PackageArchive.GetEntry('manifest.json')
        if ($null -eq $ManifestEntry) { throw 'The v727 package has no manifest.json.' }
        $Reader = [IO.StreamReader]::new($ManifestEntry.Open())
        try { $ManifestJson = $Reader.ReadToEnd() } finally { $Reader.Dispose() }
    } finally {
        $PackageArchive.Dispose()
    }
    $Manifest = $ManifestJson | ConvertFrom-Json
    if ([int]$Manifest.version -ne 727 -or $Manifest.name -cne 'StreamplayForAuras' -or
        $Manifest.pluginClassName -cne 'com.phisher98.StreamPlayPlugin') {
        throw 'The package manifest does not match StreamplayForAuras v727.'
    }
    [IO.File]::WriteAllText((Join-Path $StageRoot 'manifest.json'), $ManifestJson, [Text.UTF8Encoding]::new($false))
    Copy-Item -LiteralPath $RebuildScript -Destination (Join-Path $StageRoot 'build-v727.ps1')
    Copy-Item -LiteralPath $SourceReadme -Destination (Join-Path $StageRoot 'README.md')

    $ManifestHash = (Get-FileHash -LiteralPath (Join-Path $StageRoot 'manifest.json') -Algorithm SHA256).Hash.ToLowerInvariant()
    $JarHash = (Get-FileHash -LiteralPath (Join-Path $StageRoot 'tools\smali-3.0.10-fat-release.jar') -Algorithm SHA256).Hash.ToLowerInvariant()
    $Metadata = [ordered]@{
        plugin = 'StreamplayForAuras'
        version = 727
        archive_sha256 = $PackageHash
        package_size_bytes = $PackageSize
        dex_sha256 = $DexHash
        manifest_sha256 = $ManifestHash
        smali_jar_sha256 = $JarHash
        provider_count = 75
        catalog_rails = 15
        source_base = 'StreamPlay v715 lineage, updated v724 package; v727 is the v725 repaired DEX with manifest version 727'
        changed_smali_classes = @('com.phisher98.ProvidersListKt')
    }
    $MetadataJson = ConvertTo-Json -InputObject $Metadata -Depth 8
    [IO.File]::WriteAllText((Join-Path $StageRoot 'metadata.json'), ($MetadataJson + [Environment]::NewLine), [Text.UTF8Encoding]::new($false))
    [IO.File]::WriteAllText($MetadataPath, ($MetadataJson + [Environment]::NewLine), [Text.UTF8Encoding]::new($false))

    [IO.Compression.ZipFile]::CreateFromDirectory($StageRoot, $OutputPath, [IO.Compression.CompressionLevel]::Optimal, $false)
    $SourceHash = (Get-FileHash -LiteralPath $OutputPath -Algorithm SHA256).Hash.ToLowerInvariant()
    "Source archive: $OutputPath"
    "Source SHA-256: $SourceHash"
    "Embedded package DEX SHA-256: $DexHash"
} finally {
    $SourceZip.Dispose()
}
