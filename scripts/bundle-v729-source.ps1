[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)][string] $SmaliRoot,
    [Parameter(Mandatory = $true)][string] $PackagePath,
    [string] $OutputPath = (Join-Path (Split-Path $PSScriptRoot -Parent) 'source\StreamplayForAuras-v729-smali.zip')
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression.FileSystem

$RepositoryRoot = Split-Path $PSScriptRoot -Parent
$SourceRoot = Join-Path $RepositoryRoot 'source'
$BaseSourceArchive = Join-Path $SourceRoot 'StreamplayForAuras-v727-smali.zip'
$BuildScript = Join-Path $SourceRoot 'build-v729.ps1'
$SourceReadme = Join-Path $SourceRoot 'README.md'
$MetadataPath = Join-Path $SourceRoot 'metadata.json'
$ExpectedPackageHash = '1ca03994c73f9d1fd7bf23abda05eb1b4a6f48f47f0977fac689ef1aaafa2e70'
$ExpectedDexHash = '5b1de21c7bca7a0b11e2b02609febf6cfeb3326595265d92f64a33950d21ae4d'
$ExpectedManifestHash = 'b62a6b7fef6721fe6677a118b062f715590a1d3e752d4bec7d3b4ed46b53cadf'
$ExpectedPackageSize = 2273385
$ExpectedSmaliJarHash = '32fa0e88a6c397b3922201adf5f3e534fbaed5a663c71d0c558c3ddce0af844a'

foreach ($RequiredPath in @($SmaliRoot, $PackagePath, $BaseSourceArchive, $BuildScript, $SourceReadme)) {
    if (-not (Test-Path -LiteralPath $RequiredPath)) {
        throw "Required v729 source input is missing: $RequiredPath"
    }
}

$SmaliRoot = (Resolve-Path -LiteralPath $SmaliRoot).Path
$PackagePath = (Resolve-Path -LiteralPath $PackagePath).Path
$ClassCount = @(Get-ChildItem -LiteralPath $SmaliRoot -Filter '*.smali' -Recurse -File).Count
if ($ClassCount -ne 2322) {
    throw "Expected 2,322 Smali class files; found $ClassCount."
}
$PackageHash = (Get-FileHash -LiteralPath $PackagePath -Algorithm SHA256).Hash.ToLowerInvariant()
$PackageSize = (Get-Item -LiteralPath $PackagePath).Length
if ($PackageHash -cne $ExpectedPackageHash -or $PackageSize -ne $ExpectedPackageSize) {
    throw 'The package does not match the pinned v729 archive hash and size.'
}

$PackageArchive = [IO.Compression.ZipFile]::OpenRead($PackagePath)
try {
    $Entries = @($PackageArchive.Entries | ForEach-Object FullName | Sort-Object)
    if (($Entries -join '|') -cne 'classes.dex|manifest.json') {
        throw 'The v729 package must contain exactly classes.dex and manifest.json.'
    }

    $DexEntry = $PackageArchive.GetEntry('classes.dex')
    $DexStream = $DexEntry.Open()
    $Sha = [Security.Cryptography.SHA256]::Create()
    try { $DexHash = [Convert]::ToHexString($Sha.ComputeHash($DexStream)).ToLowerInvariant() }
    finally { $Sha.Dispose(); $DexStream.Dispose() }

    $ManifestEntry = $PackageArchive.GetEntry('manifest.json')
    $ManifestStream = $ManifestEntry.Open()
    $ManifestMemory = [IO.MemoryStream]::new()
    try {
        $ManifestStream.CopyTo($ManifestMemory)
        $ManifestBytes = $ManifestMemory.ToArray()
    } finally {
        $ManifestMemory.Dispose()
        $ManifestStream.Dispose()
    }
} finally {
    $PackageArchive.Dispose()
}

$ManifestHash = [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($ManifestBytes)).ToLowerInvariant()
$Manifest = [Text.Encoding]::UTF8.GetString($ManifestBytes) | ConvertFrom-Json
if ($DexHash -cne $ExpectedDexHash -or $ManifestHash -cne $ExpectedManifestHash -or
    [int]$Manifest.version -ne 729 -or $Manifest.name -cne 'StreamplayForAuras' -or
    $Manifest.pluginClassName -cne 'com.phisher98.StreamPlayPlugin' -or
    $Manifest.requiresResources -ne $false) {
    throw 'The v729 DEX or manifest differs from the pinned release metadata.'
}

$OutputPath = [IO.Path]::GetFullPath($OutputPath)
$SourcePrefix = [IO.Path]::GetFullPath($SourceRoot).TrimEnd([IO.Path]::DirectorySeparatorChar) + [IO.Path]::DirectorySeparatorChar
if (-not $OutputPath.StartsWith($SourcePrefix, [StringComparison]::OrdinalIgnoreCase) -or
    (Test-Path -LiteralPath $OutputPath)) {
    throw "Refusing an unexpected or existing source archive output: $OutputPath"
}

$TempRoot = [IO.Path]::GetFullPath([IO.Path]::GetTempPath()).TrimEnd([IO.Path]::DirectorySeparatorChar) + [IO.Path]::DirectorySeparatorChar
$StageRoot = [IO.Path]::GetFullPath((Join-Path $TempRoot ('auras-v729-source-' + [Guid]::NewGuid().ToString('N'))))
if (-not $StageRoot.StartsWith($TempRoot, [StringComparison]::OrdinalIgnoreCase)) {
    throw 'Source staging path escaped the Windows temporary directory.'
}
New-Item -ItemType Directory -Path $StageRoot | Out-Null

try {
    Copy-Item -LiteralPath $SmaliRoot -Destination (Join-Path $StageRoot 'smali') -Recurse

    $BaseArchive = [IO.Compression.ZipFile]::OpenRead($BaseSourceArchive)
    try {
        foreach ($EntryName in @('tools/smali-3.0.10-fat-release.jar', 'LICENSE')) {
            $Entry = $BaseArchive.GetEntry($EntryName)
            if ($null -eq $Entry) { throw "The v727 source snapshot is missing $EntryName." }
            $Destination = Join-Path $StageRoot ($EntryName -replace '/', '\')
            New-Item -ItemType Directory -Path (Split-Path $Destination -Parent) -Force | Out-Null
            [IO.Compression.ZipFileExtensions]::ExtractToFile($Entry, $Destination, $false)
        }
    } finally {
        $BaseArchive.Dispose()
    }

    $SmaliJar = Join-Path $StageRoot 'tools\smali-3.0.10-fat-release.jar'
    $JarHash = (Get-FileHash -LiteralPath $SmaliJar -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($JarHash -cne $ExpectedSmaliJarHash) {
        throw 'The copied Smali assembler does not match the pinned SHA-256.'
    }

    [IO.File]::WriteAllBytes((Join-Path $StageRoot 'manifest.json'), $ManifestBytes)
    Copy-Item -LiteralPath $BuildScript -Destination (Join-Path $StageRoot 'build-v729.ps1')
    Copy-Item -LiteralPath $SourceReadme -Destination (Join-Path $StageRoot 'README.md')

    $ChangedClasses = @(
        'com.phisher98.StreamPlay',
        'com.phisher98.StreamPlay$Companion',
        'com.phisher98.StreamPlay$Companion$getDomains$1',
        'com.phisher98.StreamPlay$Companion$downloadDomains$1',
        'com.phisher98.StreamPlay$Companion$getDomains$lambda$1$$inlined$getKey$1',
        'com.phisher98.StreamPlay$Companion$parseDomains$lambda$1$$inlined$tryParseJson$1',
        'com.phisher98.StreamPlay$Companion$refreshDomainsInBackgroundOnce$1',
        'com.phisher98.StreamPlay$$ExternalSyntheticLambda3'
    )
    $Metadata = [ordered]@{
        plugin = 'StreamplayForAuras'
        version = 729
        archive_sha256 = $PackageHash
        package_size_bytes = $PackageSize
        dex_sha256 = $DexHash
        manifest_sha256 = $ManifestHash
        smali_jar_sha256 = $JarHash
        class_count = $ClassCount
        provider_count = 75
        catalog_rails = 15
        base_version = 727
        base_archive_sha256 = 'be855a80410ae70c8fbf675157e78d87399e7c2003518835506d168d8ce1f033'
        base_dex_sha256 = 'd63f52c7d82be774b7ae40c6268fb11b00678da7c679e1df18be6598380b24ae'
        upstream_streamplay_version = 719
        upstream_archive_sha256 = 'cbe7af2fda9f6783d29b441481f604eaeae2a99647f8ffa2d1c4504870c71299'
        source_scope = 'v719 domain-refresh closure and search-card media-type/person handling; preserved HomeCardYear mapping; v729 Orbit verifier register repair.'
        changed_smali_classes = $ChangedClasses
        orbit_enablement = 'Passed on Orbit 1.0.0.14 TV emulator AurasOrbitPreviewTV, profile Settings_QA.'
        user_reported_status = 'User reports v729 works well; specific playback title and device were not supplied.'
        playback_independently_tested = $false
        physical_phone_tested = $false
    }
    $MetadataJson = ConvertTo-Json -InputObject $Metadata -Depth 8
    $Utf8NoBom = [Text.UTF8Encoding]::new($false)
    [IO.File]::WriteAllText((Join-Path $StageRoot 'metadata.json'), ($MetadataJson + [Environment]::NewLine), $Utf8NoBom)
    [IO.File]::WriteAllText($MetadataPath, ($MetadataJson + [Environment]::NewLine), $Utf8NoBom)

    New-Item -ItemType Directory -Path (Split-Path $OutputPath -Parent) -Force | Out-Null
    [IO.Compression.ZipFile]::CreateFromDirectory($StageRoot, $OutputPath, [IO.Compression.CompressionLevel]::Optimal, $false)
    $SourceHash = (Get-FileHash -LiteralPath $OutputPath -Algorithm SHA256).Hash.ToLowerInvariant()
    "Source archive: $OutputPath"
    "Source archive SHA-256: $SourceHash"
    "Source classes: $ClassCount"
    "Embedded package DEX SHA-256: $DexHash"
} finally {
    $ResolvedStageRoot = [IO.Path]::GetFullPath($StageRoot)
    if ($ResolvedStageRoot.StartsWith($TempRoot, [StringComparison]::OrdinalIgnoreCase) -and
        (Test-Path -LiteralPath $ResolvedStageRoot)) {
        Remove-Item -LiteralPath $ResolvedStageRoot -Recurse -Force
    }
}
