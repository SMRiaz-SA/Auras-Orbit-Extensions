[CmdletBinding()]
param(
    [string] $OutputPath = (Join-Path $PSScriptRoot 'build\StreamplayForAuras-v729.cs3')
)

$ErrorActionPreference = 'Stop'
$SmaliJar = Join-Path $PSScriptRoot 'tools\smali-3.0.10-fat-release.jar'
$SmaliRoot = Join-Path $PSScriptRoot 'smali'
$ManifestPath = Join-Path $PSScriptRoot 'manifest.json'
$MetadataPath = Join-Path $PSScriptRoot 'metadata.json'

foreach ($RequiredPath in @($SmaliJar, $SmaliRoot, $ManifestPath, $MetadataPath)) {
    if (-not (Test-Path -LiteralPath $RequiredPath)) {
        throw "Required v729 source input is missing: $RequiredPath"
    }
}
if (-not (Get-Command java -ErrorAction SilentlyContinue)) {
    throw 'Java is required on PATH.'
}

$Metadata = Get-Content -LiteralPath $MetadataPath -Raw | ConvertFrom-Json
$Manifest = Get-Content -LiteralPath $ManifestPath -Raw | ConvertFrom-Json
if ([int]$Metadata.version -ne 729 -or [int]$Manifest.version -ne 729 -or
    $Manifest.name -cne 'StreamplayForAuras' -or
    $Manifest.pluginClassName -cne 'com.phisher98.StreamPlayPlugin' -or
    $Manifest.requiresResources -ne $false) {
    throw 'Source metadata or plugin manifest does not identify StreamplayForAuras v729.'
}

$ManifestHash = (Get-FileHash -LiteralPath $ManifestPath -Algorithm SHA256).Hash.ToLowerInvariant()
if ($ManifestHash -cne $Metadata.manifest_sha256) {
    throw 'The plugin manifest hash does not match the v729 source metadata.'
}

$ClassCount = @(Get-ChildItem -LiteralPath $SmaliRoot -Filter '*.smali' -Recurse -File).Count
if ($ClassCount -ne 2322) {
    throw "Expected 2,322 Smali class files; found $ClassCount."
}

$JarHash = (Get-FileHash -LiteralPath $SmaliJar -Algorithm SHA256).Hash.ToLowerInvariant()
if ($JarHash -cne $Metadata.smali_jar_sha256) {
    throw 'The Smali assembler hash does not match the v729 source metadata.'
}

$TempParent = [IO.Path]::GetFullPath([IO.Path]::GetTempPath()).TrimEnd([IO.Path]::DirectorySeparatorChar) + [IO.Path]::DirectorySeparatorChar
$WorkRoot = [IO.Path]::GetFullPath((Join-Path $TempParent "streamplay-v729-$([Guid]::NewGuid().ToString('N'))"))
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
    $ResolvedWorkRoot = [IO.Path]::GetFullPath($WorkRoot)
    if ($ResolvedWorkRoot.StartsWith($TempParent, [StringComparison]::OrdinalIgnoreCase) -and
        (Test-Path -LiteralPath $ResolvedWorkRoot)) {
        Remove-Item -LiteralPath $ResolvedWorkRoot -Recurse -Force
    }
}
