[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string] $FeedPath
)

$ErrorActionPreference = 'Stop'

function Invoke-Git {
    param(
        [Parameter(Mandatory = $true)][string] $Directory,
        [Parameter(Mandatory = $true)][string[]] $GitArgs
    )

    & git -C $Directory @GitArgs
    if ($LASTEXITCODE -ne 0) {
        throw "git $($GitArgs -join ' ') failed with exit code $LASTEXITCODE."
    }
}

if ($env:GITHUB_EVENT_NAME -cne 'workflow_dispatch' -or
    $env:GITHUB_REF -cne 'refs/heads/main' -or
    $env:GITHUB_REPOSITORY -cne 'SMRiaz-SA/Auras-Orbit-Extensions') {
    throw 'Publishing is allowed only from a workflow_dispatch run on this repository main branch.'
}
if ([string]::IsNullOrWhiteSpace($env:RUNNER_TEMP)) {
    throw 'RUNNER_TEMP is not available; refusing to create a feed worktree.'
}

$RepositoryRoot = [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
$FeedPath = [System.IO.Path]::GetFullPath($FeedPath)
$TempRoot = [System.IO.Path]::GetFullPath($env:RUNNER_TEMP).TrimEnd(
    [char[]]@([System.IO.Path]::DirectorySeparatorChar, [System.IO.Path]::AltDirectorySeparatorChar))
$TempPrefix = $TempRoot + [System.IO.Path]::DirectorySeparatorChar
if (-not $FeedPath.StartsWith($TempPrefix, [System.StringComparison]::OrdinalIgnoreCase)) {
    throw "Feed output must be under RUNNER_TEMP: $FeedPath"
}

$ExpectedRemote = 'https://github.com/SMRiaz-SA/Auras-Orbit-Extensions'
$RemoteUrl = (& git -C $RepositoryRoot remote get-url origin).Trim().TrimEnd('/')
$RemoteUrl = $RemoteUrl -replace '\.git$', ''
if ($LASTEXITCODE -ne 0 -or $RemoteUrl -cne $ExpectedRemote) {
    throw "The origin remote is not the expected public repository: $RemoteUrl"
}

$CurrentBranch = (& git -C $RepositoryRoot branch --show-current).Trim()
if ($LASTEXITCODE -ne 0 -or $CurrentBranch -cne 'main') {
    throw "The publication checkout must be on main; current branch is '$CurrentBranch'."
}

$FeedItems = @(Get-ChildItem -LiteralPath $FeedPath -Force)
$FeedFiles = @($FeedItems | Where-Object { -not $_.PSIsContainer } | Select-Object -ExpandProperty Name)
if ($FeedItems.Count -ne 3 -or $FeedFiles.Count -ne 3 -or
    $FeedFiles -notcontains 'StreamplayForAuras.cs3' -or
    $FeedFiles -notcontains 'plugins.json' -or
    $FeedFiles -notcontains 'repo.json') {
    throw 'Feed input must contain exactly StreamplayForAuras.cs3, plugins.json, and repo.json.'
}

$PluginIndexJson = Get-Content -LiteralPath (Join-Path $FeedPath 'plugins.json') -Raw
if (-not $PluginIndexJson.TrimStart().StartsWith('[')) {
    throw 'The feed plugin index root must be a JSON array.'
}
$PluginList = @(ConvertFrom-Json -InputObject $PluginIndexJson)
if ($PluginList -isnot [array] -or $PluginList.Count -ne 1 -or
    $PluginList[0].name -cne 'StreamplayForAuras' -or [int]$PluginList[0].version -lt 1) {
    throw 'The feed plugin index must be a one-entry JSON array for StreamplayForAuras.'
}
$Version = [int]$PluginList[0].version

$RemoteLines = & git -C $RepositoryRoot ls-remote --heads origin refs/heads/builds
if ($LASTEXITCODE -ne 0) {
    throw 'Could not query the remote builds branch.'
}
$BuildsExists = @($RemoteLines | Where-Object { $_ -match '\srefs/heads/builds$' }).Count -gt 0

$RunId = ([string]$env:GITHUB_RUN_ID -replace '[^0-9]', '')
$RunAttempt = ([string]$env:GITHUB_RUN_ATTEMPT -replace '[^0-9]', '')
if ([string]::IsNullOrWhiteSpace($RunId) -or [string]::IsNullOrWhiteSpace($RunAttempt)) {
    throw 'GitHub run identifiers are missing; refusing to create a worktree.'
}
$WorktreePath = Join-Path $TempRoot "auras-builds-$RunId-$RunAttempt"
if (Test-Path -LiteralPath $WorktreePath) {
    throw "Feed worktree already exists: $WorktreePath"
}

$OrphanBranch = "auras-feed-init-$RunId-$RunAttempt"
$WorktreeCreated = $false
$OrphanBranchCreated = $false
try {
    if ($BuildsExists) {
        Invoke-Git -Directory $RepositoryRoot -GitArgs @('fetch', '--no-tags', 'origin', '+refs/heads/builds:refs/remotes/origin/builds')
        Invoke-Git -Directory $RepositoryRoot -GitArgs @('worktree', 'add', '--detach', $WorktreePath, 'refs/remotes/origin/builds')
    } else {
        Invoke-Git -Directory $RepositoryRoot -GitArgs @('worktree', 'add', '--detach', $WorktreePath, 'HEAD')
    }
    $WorktreeCreated = $true

    if (-not $BuildsExists) {
        Invoke-Git -Directory $WorktreePath -GitArgs @('checkout', '--orphan', $OrphanBranch)
        $OrphanBranchCreated = $true
    }

    # The worktree is newly created under RUNNER_TEMP. Clear its checked-out
    # feed contents so builds contains only the generated repository files.
    Invoke-Git -Directory $WorktreePath -GitArgs @('rm', '-r', '-f', '--ignore-unmatch', '.')
    Invoke-Git -Directory $WorktreePath -GitArgs @('clean', '-f', '-d', '-x')
    Get-ChildItem -LiteralPath $FeedPath -File | Copy-Item -Destination $WorktreePath
    Invoke-Git -Directory $WorktreePath -GitArgs @('add', '--all')

    & git -C $WorktreePath diff --cached --quiet
    $DiffExitCode = $LASTEXITCODE
    if ($DiffExitCode -eq 0) {
        "The builds branch already contains StreamplayForAuras v$Version; no commit was needed."
        return
    }
    if ($DiffExitCode -ne 1) {
        throw "Could not compare staged feed contents (git exit $DiffExitCode)."
    }

    Invoke-Git -Directory $WorktreePath -GitArgs @(
        '-c', 'user.name=github-actions[bot]',
        '-c', 'user.email=41898282+github-actions[bot]@users.noreply.github.com',
        'commit', '-m', "Publish StreamplayForAuras v$Version")
    $CommitSha = (& git -C $WorktreePath rev-parse HEAD).Trim()
    if ($LASTEXITCODE -ne 0) {
        throw 'Could not read the feed commit after creating it.'
    }

    # No force push: updates must advance the existing builds history.
    Invoke-Git -Directory $WorktreePath -GitArgs @('push', 'origin', 'HEAD:refs/heads/builds')
    $UpdatedRemoteLines = & git -C $RepositoryRoot ls-remote --heads origin refs/heads/builds
    if ($LASTEXITCODE -ne 0) {
        throw 'Could not verify the published builds branch.'
    }
    $PublishedSha = (($UpdatedRemoteLines | Select-Object -First 1) -split '\s+')[0]
    if ($PublishedSha -cne $CommitSha) {
        throw "Remote builds branch resolved to '$PublishedSha', expected '$CommitSha'."
    }

    "Published StreamplayForAuras v$Version to builds at $CommitSha."
} finally {
    if ($WorktreeCreated -and (Test-Path -LiteralPath $WorktreePath)) {
        & git -C $RepositoryRoot worktree remove --force $WorktreePath | Out-Null
        if ($LASTEXITCODE -ne 0) {
            Write-Warning "Could not remove temporary feed worktree: $WorktreePath"
        }
    }
    if ($OrphanBranchCreated) {
        & git -C $RepositoryRoot branch -D $OrphanBranch | Out-Null
        if ($LASTEXITCODE -ne 0) {
            Write-Warning "Could not remove temporary orphan branch: $OrphanBranch"
        }
    }
}
