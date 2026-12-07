[CmdletBinding()]
param(
    [string] $OutputPath = (Join-Path $PSScriptRoot 'build\StreamplayForAuras-v733.cs3')
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

$SmaliJar = Join-Path $PSScriptRoot 'tools\smali-3.0.10-fat-release.jar'
$SmaliRoot = Join-Path $PSScriptRoot 'smali'
$ManifestPath = Join-Path $PSScriptRoot 'manifest.json'
$MetadataPath = Join-Path $PSScriptRoot 'metadata.json'

foreach ($RequiredPath in @($SmaliJar, $SmaliRoot, $ManifestPath, $MetadataPath)) {
    if (-not (Test-Path -LiteralPath $RequiredPath)) {
        throw "Required v733 source input is missing: $RequiredPath"
    }
}
if (-not (Get-Command java -ErrorAction SilentlyContinue)) {
    throw 'Java is required on PATH.'
}

$Metadata = Get-Content -LiteralPath $MetadataPath -Raw | ConvertFrom-Json
$Manifest = Get-Content -LiteralPath $ManifestPath -Raw | ConvertFrom-Json
if ([int]$Metadata.version -ne 733 -or [int]$Manifest.version -ne 733 -or
    $Manifest.name -cne 'StreamplayForAuras' -or
    $Manifest.pluginClassName -cne 'com.phisher98.StreamPlayPlugin' -or
    $Manifest.requiresResources -ne $false) {
    throw 'Source metadata or plugin manifest does not identify StreamplayForAuras v733.'
}

$ManifestHash = (Get-FileHash -LiteralPath $ManifestPath -Algorithm SHA256).Hash.ToLowerInvariant()
if ($ManifestHash -cne $Metadata.manifest_sha256) {
    throw 'The plugin manifest hash does not match v733 source metadata.'
}
$JarHash = (Get-FileHash -LiteralPath $SmaliJar -Algorithm SHA256).Hash.ToLowerInvariant()
if ($JarHash -cne $Metadata.smali_jar_sha256) {
    throw 'The Smali assembler hash does not match v733 source metadata.'
}
$ClassCount = @(Get-ChildItem -LiteralPath $SmaliRoot -Filter '*.smali' -Recurse -File).Count
if ($ClassCount -ne [int]$Metadata.class_count) {
    throw "Expected $($Metadata.class_count) Smali classes; found $ClassCount."
}

$TempParent = [IO.Path]::GetFullPath([IO.Path]::GetTempPath()).TrimEnd([IO.Path]::DirectorySeparatorChar) + [IO.Path]::DirectorySeparatorChar
$WorkRoot = [IO.Path]::GetFullPath((Join-Path $TempParent "streamplay-v733-$([Guid]::NewGuid().ToString('N'))"))
if (-not $WorkRoot.StartsWith($TempParent, [StringComparison]::OrdinalIgnoreCase)) {
    throw 'Temporary build path escaped the Windows temporary directory.'
}
New-Item -ItemType Directory -Path $WorkRoot | Out-Null

try {
    $DexPath = Join-Path $WorkRoot 'classes.dex'
    & java -jar $SmaliJar assemble --api 21 --jobs 2 -o $DexPath $SmaliRoot
    if ($LASTEXITCODE -ne 0) {
        throw "Smali assembly failed with exit code $LASTEXITCODE."
    }
    $DexHash = (Get-FileHash -LiteralPath $DexPath -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($DexHash -cne $Metadata.dex_sha256) {
        throw "Assembled DEX SHA-256 mismatch: $DexHash"
    }

    $ResolvedOutput = [IO.Path]::GetFullPath($OutputPath)
    if (Test-Path -LiteralPath $ResolvedOutput) {
        throw "Refusing to overwrite existing output: $ResolvedOutput"
    }
    New-Item -ItemType Directory -Path (Split-Path -Parent $ResolvedOutput) -Force | Out-Null
    $OutputStream = [IO.File]::Open($ResolvedOutput, [IO.FileMode]::CreateNew, [IO.FileAccess]::ReadWrite, [IO.FileShare]::None)
    try {
        $Archive = [IO.Compression.ZipArchive]::new($OutputStream, [IO.Compression.ZipArchiveMode]::Create, $false)
        try {
            foreach ($Name in @('classes.dex', 'manifest.json')) {
                $SourcePath = if ($Name -eq 'classes.dex') { $DexPath } else { $ManifestPath }
                $Entry = $Archive.CreateEntry($Name, [IO.Compression.CompressionLevel]::Optimal)
                $EntryStream = $Entry.Open()
                try {
                    $InputStream = [IO.File]::OpenRead($SourcePath)
                    try { $InputStream.CopyTo($EntryStream) } finally { $InputStream.Dispose() }
                } finally {
                    $EntryStream.Dispose()
                }
            }
        } finally {
            $Archive.Dispose()
        }
    } finally {
        $OutputStream.Dispose()
    }

    $Package = [IO.Compression.ZipFile]::OpenRead($ResolvedOutput)
    try {
        $Entries = @($Package.Entries | ForEach-Object FullName | Sort-Object)
        if (($Entries -join '|') -cne 'classes.dex|manifest.json') {
            throw 'The v733 package must contain exactly classes.dex and manifest.json.'
        }
    } finally {
        $Package.Dispose()
    }
    $PackageHash = (Get-FileHash -LiteralPath $ResolvedOutput -Algorithm SHA256).Hash.ToLowerInvariant()
    "Package: $ResolvedOutput"
    "Size: $((Get-Item -LiteralPath $ResolvedOutput).Length) bytes"
    "SHA-256: $PackageHash"
    "Embedded DEX SHA-256: $DexHash"
} finally {
    if ((Test-Path -LiteralPath $WorkRoot) -and
        [IO.Path]::GetFullPath($WorkRoot).StartsWith($TempParent, [StringComparison]::OrdinalIgnoreCase)) {
        Remove-Item -LiteralPath $WorkRoot -Recurse -Force
    }
}
