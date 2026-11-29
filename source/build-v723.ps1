[CmdletBinding()]
param(
    [string] $OutputPath = (Join-Path $PSScriptRoot 'build\StreamplayForAuras-v723.cs3')
)

$ErrorActionPreference = 'Stop'
$SmaliJar = Join-Path $PSScriptRoot 'tools\smali-3.0.10-fat-release.jar'
$SmaliRoot = Join-Path $PSScriptRoot 'smali'
$ManifestPath = Join-Path $PSScriptRoot 'manifest.json'
$MetadataPath = Join-Path $PSScriptRoot 'metadata.json'

foreach ($RequiredPath in @($SmaliJar, $SmaliRoot, $ManifestPath, $MetadataPath)) {
    if (-not (Test-Path -LiteralPath $RequiredPath)) {
        throw "Required source input is missing: $RequiredPath"
    }
}
if (-not (Get-Command java -ErrorAction SilentlyContinue)) {
    throw 'Java is required on PATH.'
}

$Metadata = Get-Content -LiteralPath $MetadataPath -Raw | ConvertFrom-Json
$Manifest = Get-Content -LiteralPath $ManifestPath -Raw | ConvertFrom-Json
if ($Metadata.version -ne 723 -or $Manifest.version -ne 723 -or
    $Manifest.name -ne 'StreamplayForAuras' -or
    $Manifest.pluginClassName -ne 'com.phisher98.StreamPlayPlugin') {
    throw 'Source metadata or plugin manifest does not identify StreamplayForAuras v723.'
}

$JarHash = (Get-FileHash -LiteralPath $SmaliJar -Algorithm SHA256).Hash.ToLowerInvariant()
if ($JarHash -ne $Metadata.smali_jar_sha256) {
    throw 'The Smali assembler hash does not match the published source metadata.'
}

$TempParent = [IO.Path]::GetFullPath($env:TEMP).TrimEnd([IO.Path]::DirectorySeparatorChar) + [IO.Path]::DirectorySeparatorChar
$WorkRoot = [IO.Path]::GetFullPath((Join-Path $TempParent "streamplay-v723-$([Guid]::NewGuid().ToString('N'))"))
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
    if ($DexHash -ne $Metadata.dex_sha256) {
        throw "Assembled DEX SHA-256 mismatch: $DexHash"
    }

    $ResolvedOutput = [IO.Path]::GetFullPath($OutputPath)
    if (Test-Path -LiteralPath $ResolvedOutput) {
        throw "Refusing to overwrite existing output: $ResolvedOutput"
    }
    $OutputDirectory = Split-Path -Parent $ResolvedOutput
    New-Item -ItemType Directory -Path $OutputDirectory -Force | Out-Null

    Add-Type -AssemblyName System.IO.Compression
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

    $Package = Get-Item -LiteralPath $ResolvedOutput
    $PackageHash = (Get-FileHash -LiteralPath $ResolvedOutput -Algorithm SHA256).Hash.ToLowerInvariant()
    "Package: $($Package.FullName)"
    "Size: $($Package.Length) bytes"
    "SHA-256: $PackageHash"
    "Embedded DEX SHA-256: $DexHash"
} finally {
    if (Test-Path -LiteralPath $WorkRoot) {
        Remove-Item -LiteralPath $WorkRoot -Recurse -Force
    }
}
