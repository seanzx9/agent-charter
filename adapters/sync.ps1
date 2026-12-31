param(
    [Parameter(Mandatory = $true)]
    [string]$TargetDir,

    [ValidateSet("link", "copy")]
    [string]$Mode = "copy",

    [switch]$InitAgentsMd,
    [switch]$Track
)

$ErrorActionPreference = "Stop"
$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)

if ($Track -and $Mode -eq "link") {
    throw "Cannot use -Track with -Mode link (links point to a local path outside the repo)."
}

$CoreRepoRoot = [IO.Path]::GetFullPath((Split-Path -Parent $PSScriptRoot))
$CoreDistDir = [IO.Path]::GetFullPath((Join-Path $CoreRepoRoot "core"))

if (-not (Test-Path -LiteralPath (Join-Path $CoreDistDir "CORE.md") -PathType Leaf)) {
    throw "Missing core distribution files at: $CoreDistDir"
}

if (-not (Test-Path -LiteralPath $TargetDir -PathType Container)) {
    throw "Target directory does not exist or is not a directory: $TargetDir"
}

$ResolvedTarget = [IO.Path]::GetFullPath((Resolve-Path -LiteralPath $TargetDir).Path)
$RepoPrefix = $CoreRepoRoot.TrimEnd('\', '/') + [IO.Path]::DirectorySeparatorChar
if ($ResolvedTarget.Equals($CoreRepoRoot, [StringComparison]::OrdinalIgnoreCase) -or
    $ResolvedTarget.StartsWith($RepoPrefix, [StringComparison]::OrdinalIgnoreCase)) {
    throw "Target directory cannot be inside the agent-charter repository: $ResolvedTarget"
}

$DestCore = Join-Path $ResolvedTarget ".agent-charter"

# 1. Clean existing .agent-charter (junction, symlink, or read-only folder)
$existing = Get-Item -LiteralPath $DestCore -Force -ErrorAction SilentlyContinue
if ($null -ne $existing) {
    if ($existing.Attributes -band [IO.FileAttributes]::ReparsePoint) {
        if ($existing.PSIsContainer) {
            [IO.Directory]::Delete($DestCore)
        } else {
            [IO.File]::Delete($DestCore)
        }
    } elseif ($existing.PSIsContainer) {
        Get-ChildItem -LiteralPath $DestCore -Recurse -Force -ErrorAction SilentlyContinue | ForEach-Object {
            if ($_.Attributes -band [IO.FileAttributes]::ReadOnly) {
                $_.Attributes = $_.Attributes -band (-bnot [IO.FileAttributes]::ReadOnly)
            }
        }
        Remove-Item -LiteralPath $DestCore -Recurse -Force
    } else {
        if ($existing.Attributes -band [IO.FileAttributes]::ReadOnly) {
            $existing.Attributes = $existing.Attributes -band (-bnot [IO.FileAttributes]::ReadOnly)
        }
        Remove-Item -LiteralPath $DestCore -Force
    }
}

# 2. Link (junction to core/ only) or Copy (read-only vendored snapshot)
if ($Mode -eq "link") {
    New-Item -ItemType Junction -Path $DestCore -Target $CoreDistDir | Out-Null
    Write-Host "Linked $DestCore -> $CoreDistDir"
    Write-Host "Note: Sandboxed or containerized agents may block junctions outside the workspace; use -Mode copy there."
} else {
    $DestGates = Join-Path $DestCore "gates"
    New-Item -ItemType Directory -Path $DestGates -Force | Out-Null
    Copy-Item -LiteralPath (Join-Path $CoreDistDir "CORE.md") -Destination $DestCore -Force
    $GateFiles = @(Get-ChildItem -LiteralPath (Join-Path $CoreDistDir "gates") -Filter "*.md" -File)
    if ($GateFiles.Count -eq 0) {
        throw "No gate markdown files found in: $(Join-Path $CoreDistDir 'gates')"
    }
    $GateFiles | ForEach-Object {
        Copy-Item -LiteralPath $_.FullName -Destination $DestGates -Force
    }

    $Commit = "unknown"
    $GitCmd = Get-Command git -ErrorAction SilentlyContinue
    if ($null -ne $GitCmd -and (Test-Path -LiteralPath (Join-Path $CoreRepoRoot ".git"))) {
        $prevEap = $ErrorActionPreference
        $ErrorActionPreference = "Continue"
        $rev = (& git -C $CoreRepoRoot rev-parse --short HEAD 2>$null)
        $exitCode = $LASTEXITCODE
        $ErrorActionPreference = $prevEap
        if ($exitCode -eq 0 -and -not [string]::IsNullOrWhiteSpace($rev)) {
            $Commit = $rev.Trim()
        }
    }

    $Meta = @(
        "mode=copy"
        "source_commit=$Commit"
        "synced_at=$((Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ'))"
    ) -join "`n"
    [IO.File]::WriteAllText((Join-Path $DestCore ".sync-meta"), $Meta + "`n", $Utf8NoBom)

    Get-ChildItem -LiteralPath $DestCore -Recurse -File -Force | ForEach-Object {
        $_.IsReadOnly = $true
    }
    Write-Host "Copied core + gates to $DestCore (read-only)"
}

# 3. Exclude .agent-charter/ in local .git/info/exclude unless -Track is set
if (-not $Track) {
    $ExcludePath = $null
    $GitCmd = Get-Command git -ErrorAction SilentlyContinue
    if ($null -ne $GitCmd) {
        $prevEap = $ErrorActionPreference
        $ErrorActionPreference = "Continue"
        $rawExclude = (& git -C $ResolvedTarget rev-parse --git-path info/exclude 2>$null)
        $exitCode = $LASTEXITCODE
        $ErrorActionPreference = $prevEap
        if ($exitCode -eq 0 -and -not [string]::IsNullOrWhiteSpace($rawExclude)) {
            $trimmed = $rawExclude.Trim()
            if ([IO.Path]::IsPathRooted($trimmed)) {
                $ExcludePath = [IO.Path]::GetFullPath($trimmed)
            } else {
                $ExcludePath = [IO.Path]::GetFullPath((Join-Path $ResolvedTarget $trimmed))
            }
        }
    } elseif (Test-Path -LiteralPath (Join-Path $ResolvedTarget ".git") -PathType Container) {
        $ExcludePath = Join-Path $ResolvedTarget ".git\info\exclude"
    }

    if ($null -ne $ExcludePath) {
        $ExcludeDir = Split-Path -Parent $ExcludePath
        if (-not (Test-Path -LiteralPath $ExcludeDir -PathType Container)) {
            New-Item -ItemType Directory -Path $ExcludeDir -Force | Out-Null
        }
        if ((Test-Path -LiteralPath $ExcludePath) -and -not (Test-Path -LiteralPath $ExcludePath -PathType Leaf)) {
            throw "Exclude path is not a regular file: $ExcludePath"
        }
        $existingText = ""
        if (Test-Path -LiteralPath $ExcludePath -PathType Leaf) {
            $existingText = [IO.File]::ReadAllText($ExcludePath, $Utf8NoBom)
        }
        $lines = @($existingText -split "`r?`n" | ForEach-Object { $_.Trim() })
        if ($lines -notcontains ".agent-charter/" -and $lines -notcontains "/.agent-charter/") {
            $prefix = if ($existingText.Length -gt 0 -and -not $existingText.EndsWith("`n")) { "`n" } else { "" }
            [IO.File]::WriteAllText($ExcludePath, $existingText + $prefix + ".agent-charter/`n", $Utf8NoBom)
            Write-Host "Added .agent-charter/ to $ExcludePath"
        }
    }
}

# 4. Optionally scaffold root AGENTS.md (never overwrites existing)
if ($InitAgentsMd) {
    $DestAgents = Join-Path $ResolvedTarget "AGENTS.md"
    if (-not (Test-Path -LiteralPath $DestAgents)) {
        Copy-Item -LiteralPath (Join-Path $PSScriptRoot "AGENTS.md.tpl") -Destination $DestAgents
        Write-Host "Created $DestAgents"
    } else {
        Write-Host "Skipped AGENTS.md (already exists)"
    }
}
