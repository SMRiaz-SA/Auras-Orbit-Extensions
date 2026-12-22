[CmdletBinding()]
param(
    [string] $OutputPath = (Join-Path $PSScriptRoot 'build\StreamplayForAuras-v742.cs3')
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

$TempParent = [IO.Path]::GetFullPath([IO.Path]::GetTempPath()).TrimEnd([IO.Path]::DirectorySeparatorChar) + [IO.Path]::DirectorySeparatorChar
$ExtractRoot = $null
$BuildRoot = $null
$SourceRoot = [IO.Path]::GetFullPath($PSScriptRoot)
if (Test-Path -LiteralPath (Join-Path $PSScriptRoot 'source\smali')) { $SourceRoot = Join-Path $PSScriptRoot 'source' }
if (-not (Test-Path -LiteralPath (Join-Path $SourceRoot 'smali'))) {
    $SourceArchive = Join-Path $PSScriptRoot 'StreamplayForAuras-v742-smali.zip'
    if (-not (Test-Path -LiteralPath $SourceArchive)) { throw "Source archive is missing: $SourceArchive" }
    $ExtractRoot = [IO.Path]::GetFullPath((Join-Path $TempParent "streamplay-v742-source-$([Guid]::NewGuid().ToString('N'))"))
    if (-not $ExtractRoot.StartsWith($TempParent, [StringComparison]::OrdinalIgnoreCase)) { throw 'Source extraction path escaped the temporary directory.' }
    [IO.Compression.ZipFile]::ExtractToDirectory($SourceArchive, $ExtractRoot)
    $SourceRoot = $ExtractRoot
}

$SmaliJar = Join-Path $SourceRoot 'tools\smali-3.0.10-fat-release.jar'
$SmaliRoot = Join-Path $SourceRoot 'smali'
$ManifestPath = Join-Path $SourceRoot 'manifest.json'
$MetadataPath = Join-Path $SourceRoot 'metadata.json'
foreach ($RequiredPath in @($SmaliJar, $SmaliRoot, $ManifestPath, $MetadataPath)) {
    if (-not (Test-Path -LiteralPath $RequiredPath)) { throw "Required v742 source input is missing: $RequiredPath" }
}
if (-not (Get-Command java -ErrorAction SilentlyContinue)) { throw 'Java is required on PATH.' }

$Metadata = Get-Content -LiteralPath $MetadataPath -Raw | ConvertFrom-Json
$Manifest = Get-Content -LiteralPath $ManifestPath -Raw | ConvertFrom-Json
if ([int]$Metadata.version -ne 742 -or [int]$Manifest.version -ne 742 -or
    $Manifest.name -cne 'StreamplayForAuras' -or
    $Manifest.pluginClassName -cne 'com.phisher98.StreamPlayPlugin' -or
    $Manifest.requiresResources -ne $false) { throw 'Source metadata or plugin manifest does not identify StreamplayForAuras v742.' }
$ManifestHash = (Get-FileHash -LiteralPath $ManifestPath -Algorithm SHA256).Hash.ToLowerInvariant()
if ($ManifestHash -cne $Metadata.manifest_sha256) { throw 'Plugin manifest hash does not match v742 source metadata.' }
$JarHash = (Get-FileHash -LiteralPath $SmaliJar -Algorithm SHA256).Hash.ToLowerInvariant()
if ($JarHash -cne $Metadata.smali_jar_sha256) { throw 'Smali assembler hash does not match v742 source metadata.' }
$ClassCount = @(Get-ChildItem -LiteralPath $SmaliRoot -Filter '*.smali' -Recurse -File).Count
if ($ClassCount -ne [int]$Metadata.class_count) { throw "Expected $($Metadata.class_count) Smali classes; found $ClassCount." }

$BuildRoot = [IO.Path]::GetFullPath((Join-Path $TempParent "streamplay-v742-build-$([Guid]::NewGuid().ToString('N'))"))
if (-not $BuildRoot.StartsWith($TempParent, [StringComparison]::OrdinalIgnoreCase)) { throw 'Temporary build path escaped the Windows temporary directory.' }
New-Item -ItemType Directory -Path $BuildRoot | Out-Null
try {
    $DexPath = Join-Path $BuildRoot 'classes.dex'
    & java -jar $SmaliJar assemble --api 21 --jobs 2 -o $DexPath $SmaliRoot
    if ($LASTEXITCODE -ne 0) { throw "Smali assembly failed with exit code $LASTEXITCODE." }
    $DexHash = (Get-FileHash -LiteralPath $DexPath -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($DexHash -cne $Metadata.dex_sha256) { throw "Assembled DEX SHA-256 mismatch: $DexHash" }

    $ResolvedOutput = [IO.Path]::GetFullPath($OutputPath)
    if (Test-Path -LiteralPath $ResolvedOutput) { throw "Refusing to overwrite existing output: $ResolvedOutput" }
    New-Item -ItemType Directory -Path (Split-Path -Parent $ResolvedOutput) -Force | Out-Null
    $OutputStream = [IO.File]::Open($ResolvedOutput, [IO.FileMode]::CreateNew, [IO.FileAccess]::ReadWrite, [IO.FileShare]::None)
    try {
        $Archive = [IO.Compression.ZipArchive]::new($OutputStream, [IO.Compression.ZipArchiveMode]::Create, $false)
        try {
            foreach ($Name in @('classes.dex', 'manifest.json')) {
                $SourcePath = if ($Name -eq 'classes.dex') { $DexPath } else { $ManifestPath }
                $Entry = $Archive.CreateEntry($Name, [IO.Compression.CompressionLevel]::Optimal)
                $Entry.LastWriteTime = [DateTimeOffset]::new(2000, 1, 1, 0, 0, 0, [TimeSpan]::Zero)
                $EntryStream = $Entry.Open()
                try {
                    $InputStream = [IO.File]::OpenRead($SourcePath)
                    try { $InputStream.CopyTo($EntryStream) } finally { $InputStream.Dispose() }
                } finally { $EntryStream.Dispose() }
            }
        } finally { $Archive.Dispose() }
    } finally { $OutputStream.Dispose() }

    $Package = [IO.Compression.ZipFile]::OpenRead($ResolvedOutput)
    try {
        $Entries = @($Package.Entries | ForEach-Object FullName | Sort-Object)
        if (($Entries -join '|') -cne 'classes.dex|manifest.json') { throw 'The v742 package must contain exactly classes.dex and manifest.json.' }
    } finally { $Package.Dispose() }
    $PackageHash = (Get-FileHash -LiteralPath $ResolvedOutput -Algorithm SHA256).Hash.ToLowerInvariant()
    "Package: $ResolvedOutput"
    "Size: $((Get-Item -LiteralPath $ResolvedOutput).Length) bytes"
    "SHA-256: $PackageHash"
    "Embedded DEX SHA-256: $DexHash"
} finally {
    foreach ($CleanupPath in @($BuildRoot, $ExtractRoot)) {
        if ($CleanupPath -and (Test-Path -LiteralPath $CleanupPath) -and
            [IO.Path]::GetFullPath($CleanupPath).StartsWith($TempParent, [StringComparison]::OrdinalIgnoreCase)) {
            Remove-Item -LiteralPath $CleanupPath -Recurse -Force
        }
    }
}

