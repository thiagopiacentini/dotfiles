# =============================================================================
# bootstrap.ps1
# Phase 0: installs system prerequisites on a new Windows machine.
#
# Runs on Windows PowerShell 5.1 (the default on Windows) or PowerShell 7.
#
# Idempotent: skips anything already installed.
# =============================================================================

function Write-Step($msg) { Write-Host "==> $msg" -ForegroundColor Cyan }
function Write-Ok($msg)   { Write-Host "    OK: $msg" -ForegroundColor Green }
function Write-Skip($msg) { Write-Host "    --: $msg" -ForegroundColor DarkGray }
function Write-Warn($msg) { Write-Host "    !!: $msg" -ForegroundColor Yellow }
function Write-Err($msg)  { Write-Host "    XX: $msg" -ForegroundColor Red }

# ---------- winget ----------
Write-Step "Checking winget"
if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
    Write-Err "winget not found."
    Write-Host "    Install 'App Installer' from the Microsoft Store and run again:"
    Write-Host "    https://apps.microsoft.com/detail/9nblggh4nns1"
    exit 1
}
Write-Ok "winget available"

# ---------- Prerequisite packages ----------
# Git.Git already includes Git Bash and the Git Credential Manager.
$packages = @(
    @{ Id = 'Git.Git';                     Nome = 'Git (includes Git Bash and Credential Manager)' }
    @{ Id = 'Microsoft.PowerShell';        Nome = 'PowerShell 7' }
    @{ Id = 'Microsoft.WindowsTerminal';   Nome = 'Windows Terminal' }
    @{ Id = 'JanDeDobbeleer.OhMyPosh';     Nome = 'Oh My Posh' }
    @{ Id = 'Microsoft.VisualStudioCode';  Nome = 'VS Code' }
)

Write-Step "Installing prerequisites"
foreach ($pkg in $packages) {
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

# ---------- Update PATH for this session ----------
$env:Path = [Environment]::GetEnvironmentVariable("Path", "Machine") + ";" +
            [Environment]::GetEnvironmentVariable("Path", "User")

# ---------- Nerd Font ----------
Write-Step "Checking Nerd Font (CaskaydiaCove)"
# Check both Windows font folders:
#  - C:\Windows\Fonts                              (system-wide, requires admin to install)
#  - %LOCALAPPDATA%\Microsoft\Windows\Fonts        (per user, no admin needed)
$fontDirs = @(
    "$env:LOCALAPPDATA\Microsoft\Windows\Fonts",
    "C:\Windows\Fonts"
) | Where-Object { Test-Path $_ }

$existingFont = Get-ChildItem -Path $fontDirs -Filter "Caskaydia*NerdFont*.ttf" -ErrorAction SilentlyContinue |
                Select-Object -First 1

if ($existingFont) {
    Write-Skip "CaskaydiaCove Nerd Font already installed ($($existingFont.Directory))"
} elseif (Get-Command oh-my-posh -ErrorAction SilentlyContinue) {
    Write-Host "    installing via oh-my-posh (this may take a few seconds)..."
    # --headless = no interactive interface (TUI)
    # Redirect stderr to capture errors. Verify $LASTEXITCODE correctly.
    oh-my-posh font install CaskaydiaCove --headless 2>&1 | Out-Null
    if ($LASTEXITCODE -eq 0) {
        Write-Ok "Nerd Font installed"
    } else {
        Write-Warn "oh-my-posh font install failed (code $LASTEXITCODE)"
        Write-Warn "Fallback manual:"
        Write-Warn "  1. Download from https://www.nerdfonts.com/font-downloads (CaskaydiaCove)"
        Write-Warn "  2. Extract and right-click the .ttf files > Install"
    }
} else {
    Write-Warn "oh-my-posh is not yet on PATH in this session."
    Write-Warn "Reopen the terminal and run:"
    Write-Warn "  oh-my-posh font install CaskaydiaCove --headless"
}

# ---------- Final ----------
Write-Host ""
Write-Host "=============================================================" -ForegroundColor Green
Write-Host " Bootstrap completed!" -ForegroundColor Green
Write-Host "=============================================================" -ForegroundColor Green
Write-Host ""
Write-Host " Next steps:" -ForegroundColor Cyan
Write-Host ""
Write-Host " 1. CLOSE this terminal and open PowerShell 7 (pwsh)."
Write-Host ""
Write-Host " 2. Configure the Nerd Font in Windows Terminal and VS Code:"
Write-Host "    - Windows Terminal: Settings > Defaults > Appearance > Font"
Write-Host "      => 'CaskaydiaCove Nerd Font'"
Write-Host "    - VS Code: settings.json:"
Write-Host "      'terminal.integrated.fontFamily': `"'CaskaydiaCove Nerd Font', Consolas, monospace`""
Write-Host ""
Write-Host " 3. Return to the repo folder and run phase 1:"
Write-Host "    cd <repo-path>"
Write-Host "    Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass"
Write-Host "    .\install.ps1"
Write-Host ""
