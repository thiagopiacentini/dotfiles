# =============================================================================
# install.ps1
# Phase 1: installs dev tools and configures PowerShell + git
# to use this repo as the source of truth.
#
# Prerequisites: bootstrap.ps1 must be run first (Git, PS7, OMP, VS Code).
# Run from PowerShell 7 (pwsh) at the repo root.
#
# Usage:
#   Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
#   .\install.ps1
#
# Idempotent: can be run multiple times without breaking anything.
#
# Portability: detects its own path via $PSScriptRoot.
# =============================================================================

function Write-Step($msg) { Write-Host "==> $msg" -ForegroundColor Cyan }
function Write-Ok($msg)   { Write-Host "    OK: $msg" -ForegroundColor Green }
function Write-Skip($msg) { Write-Host "    --: $msg" -ForegroundColor DarkGray }
function Write-Warn($msg) { Write-Host "    !!: $msg" -ForegroundColor Yellow }
function Write-Err($msg)  { Write-Host "    XX: $msg" -ForegroundColor Red }

# ---------- Detect repo path ----------
$dotfilesRoot = $PSScriptRoot
if (-not $dotfilesRoot) {
    Write-Err "I could not detect the script path."
    Write-Err "Run it via its full path or enter the folder first."
    exit 1
}

$profileSource = Join-Path $dotfilesRoot 'powershell\Microsoft.PowerShell_profile.ps1'
$gitconfigSource = Join-Path $dotfilesRoot 'git\.gitconfig'

if (-not (Test-Path $profileSource)) {
    Write-Err "Profile not found at: $profileSource"
    Write-Err "Are you at the dotfiles repo root?"
    exit 1
}
Write-Step "Repo detected at: $dotfilesRoot"

# ---------- winget ----------
Write-Step "Checking winget"
if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
    Write-Err "winget not found. Run bootstrap.ps1 first."
    exit 1
}
Write-Ok "winget available"

# ---------- Tools via winget ----------
$wingetPackages = @(
    @{ Id = 'junegunn.fzf';              Nome = 'fzf' }
    @{ Id = 'ajeetdsouza.zoxide';        Nome = 'zoxide' }
    @{ Id = 'sharkdp.bat';               Nome = 'bat' }
    @{ Id = 'eza-community.eza';         Nome = 'eza' }
    @{ Id = 'dandavison.delta';          Nome = 'delta (git diff)' }
    @{ Id = 'BurntSushi.ripgrep.MSVC';   Nome = 'ripgrep' }
    @{ Id = 'JesseDuffield.lazygit';     Nome = 'lazygit' }
)

Write-Step "Installing tools (winget)"
foreach ($pkg in $wingetPackages) {
    $installed = winget list --id $pkg.Id -e 2>$null | Select-String $pkg.Id
    if ($installed) {
        Write-Skip "$($pkg.Nome) already installed"
        continue
    }
    Write-Host "    installing $($pkg.Nome)..."
    winget install --id $pkg.Id -e --accept-source-agreements --accept-package-agreements --silent | Out-Null
    if ($LASTEXITCODE -eq 0) {
        Write-Ok "$($pkg.Nome) installed"
    } else {
        Write-Warn "$($pkg.Nome) returned code $LASTEXITCODE"
    }
}

# Update PATH for this session
$env:Path = [Environment]::GetEnvironmentVariable("Path", "Machine") + ";" +
            [Environment]::GetEnvironmentVariable("Path", "User")

# ---------- PowerShell modules ----------
$psModules = @('PSFzf', 'git-aliases', 'posh-git', 'Terminal-Icons')

Write-Step "Installing PowerShell modules"
foreach ($mod in $psModules) {
    if (Get-Module -ListAvailable -Name $mod) {
        Write-Skip "$mod already installed"
        continue
    }
    try {
        Install-Module -Name $mod -Scope CurrentUser -Force -AllowClobber -ErrorAction Stop
        Write-Ok "$mod installed"
    } catch {
        Write-Err "$mod failed: $($_.Exception.Message)"
    }
}

# ---------- Configure git: [include] pointing to the repo .gitconfig ----------
Write-Step "Configuring the global .gitconfig (repo include)"
if (Test-Path $gitconfigSource) {
    # Git accepts forward slashes on any platform — safer than backslashes
    $gitconfigSourcePosix = $gitconfigSource.Replace('\\', '/')

    # Remove an old include pointing to another dotfiles/git/.gitconfig
    # (if you moved the repo, the old path becomes orphaned — clear it)
    $currentIncludes = git config --global --get-all include.path 2>$null
    if ($currentIncludes) {
        foreach ($inc in $currentIncludes) {
            if ($inc -match 'dotfiles/git/\.gitconfig$' -and $inc -ne $gitconfigSourcePosix) {
                git config --global --unset-all include.path $inc 2>$null | Out-Null
                Write-Skip "Removed obsolete include: $inc"
            }
        }
    }

    # Add the current include (idempotent: git will not duplicate it if it already exists)
    $alreadyIncluded = git config --global --get-all include.path 2>$null | Where-Object { $_ -eq $gitconfigSourcePosix }
    if ($alreadyIncluded) {
        Write-Skip "include already points to $gitconfigSourcePosix"
    } else {
        git config --global --add include.path $gitconfigSourcePosix
        Write-Ok "~/.gitconfig now includes $gitconfigSourcePosix"
    }
} else {
    Write-Warn "$gitconfigSource not found — skipping include"
}

# ---------- $env:DOTFILES permanently ----------
Write-Step "Setting `$env:DOTFILES = $dotfilesRoot"
[Environment]::SetEnvironmentVariable("DOTFILES", $dotfilesRoot, "User")
$env:DOTFILES = $dotfilesRoot
Write-Ok "Environment variable `$env:DOTFILES persisted in the user profile"

# ---------- $PROFILE as redirect ----------
Write-Step "Configuring `$PROFILE"
$profileDir = Split-Path $PROFILE -Parent
if (-not (Test-Path $profileDir)) {
    New-Item -ItemType Directory -Path $profileDir -Force | Out-Null
}

$existing = if (Test-Path $PROFILE) { Get-Content $PROFILE -Raw -ErrorAction SilentlyContinue } else { "" }

if ($existing -match [regex]::Escape($profileSource)) {
    Write-Skip "`$PROFILE already points to this repo"
} else {
    if (Test-Path $PROFILE) {
        $ts = Get-Date -Format "yyyyMMdd-HHmmss"
        $bak = "$PROFILE.bak-$ts"
        Copy-Item $PROFILE $bak
        Write-Ok "Backup of the previous `$PROFILE: $bak"
    }

    $redirectContent = @"
# Dotfiles redirect (generated by install.ps1)
# To edit the real profile:
#   code `$env:DOTFILES\powershell\Microsoft.PowerShell_profile.ps1
. "$profileSource"
"@
    Set-Content -Path $PROFILE -Value $redirectContent -NoNewline
    Write-Ok "`$PROFILE now loads: $profileSource"
}

# ---------- Verify Git identity (user.name / user.email) ----------
Write-Step "Checking Git identity (user.name / user.email)"
$userName = git config --global user.name 2>$null
$userEmail = git config --global user.email 2>$null

if ($userName -and $userEmail) {
    Write-Ok "user.name = $userName"
    Write-Ok "user.email = $userEmail"
} else {
    Write-Warn "user.name or user.email is not configured globally."
    Write-Warn "Configure it now with:"
    Write-Warn "  git config --global user.name  \"Your Name\""
    Write-Warn "  git config --global user.email \"you@example.com\""
    Write-Warn "(This resolves the `CONFIG NOT FOUND` message shown in the Oh My Posh prompt)"
}

# ---------- Final ----------
Write-Host ""
Write-Host "=============================================================" -ForegroundColor Green
Write-Host " Installation completed!" -ForegroundColor Green
Write-Host "=============================================================" -ForegroundColor Green
Write-Host ""
Write-Host " Next steps:" -ForegroundColor Cyan
Write-Host "   1. Close and reopen PowerShell 7"
Write-Host "   2. Test the Git alias:      git st, git fa, git lg"
Write-Host "   3. Test the shell alias:    gst, gco, ll, Ctrl+R, z <folder>"
Write-Host ""
Write-Host " References:" -ForegroundColor Cyan
Write-Host "   Repo:              $dotfilesRoot"
Write-Host "   Variable:          `$env:DOTFILES = `"$dotfilesRoot`""
Write-Host "   Edit profile:      code `$env:DOTFILES\powershell\Microsoft.PowerShell_profile.ps1"
Write-Host "   Edit gitconfig:    code `$dotfilesRoot\git\.gitconfig"
Write-Host ""
