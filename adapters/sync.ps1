param(
    [Parameter(Mandatory = $true)]
    [string]$TargetDir,

    [ValidateSet("link", "copy")]
    [string]$Mode = "copy",

    [switch]$InitAgentsMd
)

$ErrorActionPreference = "Stop"
$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)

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
    throw "Target directory cannot be inside the s-protocol repository: $ResolvedTarget"
}

$DestCore = Join-Path $ResolvedTarget ".s-protocol"

# 1. Clean existing .s-protocol (junction, symlink, or read-only folder)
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
    Get-ChildItem -LiteralPath (Join-Path $CoreDistDir "gates") -Filter "*.md" -File | ForEach-Object {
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

# 3. Optionally scaffold root AGENTS.md (never overwrites existing)
if ($InitAgentsMd) {
    $DestAgents = Join-Path $ResolvedTarget "AGENTS.md"
    if (-not (Test-Path -LiteralPath $DestAgents)) {
        Copy-Item -LiteralPath (Join-Path $PSScriptRoot "AGENTS.md.tpl") -Destination $DestAgents
        Write-Host "Created $DestAgents"
    } else {
        Write-Host "Skipped AGENTS.md (already exists)"
    }
}
