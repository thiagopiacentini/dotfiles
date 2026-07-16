oh-my-posh init pwsh --config "$env:POSH_THEMES_PATH/atomic.omp.json" | Invoke-Expression
Import-Module -Name Terminal-Icons


# ===== BEGIN dev-setup (managed — edit with care) =====
# Generated on 2026-06-21 22:05
# To remove: delete everything between BEGIN and END.

# My shortcuts
# Shortcut to the profile
function profile { code "$env:DOTFILES\powershell\Microsoft.PowerShell_profile.ps1" }

# Quick navigation
function ws { Set-Location 'C:\Users\thiag\workspace' }

# Version with an argument — enter the folder inside the workspace
function cdws {
    param([string]$folder)
    Set-Location (Join-Path 'C:\Users\thiag\workspace' $folder)
}
# usage: cdws eslint-plugin-a11y-essentials

# --- PSReadLine: better autocomplete and history ---
Set-PSReadLineOption -PredictionSource HistoryAndPlugin
Set-PSReadLineOption -PredictionViewStyle ListView
Set-PSReadLineOption -EditMode Windows
Set-PSReadLineKeyHandler -Key Tab -Function MenuComplete
Set-PSReadLineKeyHandler -Key UpArrow -Function HistorySearchBackward
Set-PSReadLineKeyHandler -Key DownArrow -Function HistorySearchForward

# --- PSFzf: Ctrl+R = fuzzy search in history, Ctrl+T = find files ---
if (Get-Module -ListAvailable -Name PSFzf) {
    Import-Module PSFzf
    Set-PsFzfOption -PSReadlineChordProvider 'Ctrl+t' -PSReadlineChordReverseHistory 'Ctrl+r'
}

# --- git-aliases: gco, gst, gp, gl, gaa, gcm, gcb, etc. (oh-my-zsh style) ---
if (Get-Module -ListAvailable -Name git-aliases) {
    Import-Module git-aliases -DisableNameChecking
}

# Tab completion for git, docker, kubectl, helm, aws, az, gcloud, terraform, etc.
if (Get-Module -ListAvailable -Name posh-git) {
    Import-Module posh-git
}

# --- zoxide: 'z <part-of-name>' jumps to the directory you use most ---
if (Get-Command zoxide -ErrorAction SilentlyContinue) {
    Invoke-Expression (& { (zoxide init powershell | Out-String) })
}

# --- eza: modern ls with colors and icons ---
if (Get-Command eza -ErrorAction SilentlyContinue) {
    function ll { eza -la --icons --git --group-directories-first @args }
    function lt { eza --tree --icons --level=2 --git-ignore @args }
    function ls { eza --icons --group-directories-first @args }
}

# --- Git custom functions (complement the git-aliases) ---
function glog  { git log --oneline --graph --decorate --all }
function gwip  { git add -A; git commit -m "wip" --no-verify }
function gundo { git reset --soft HEAD~1 }
function gnuke { git clean -fd; git reset --hard }

# remove local branches that no longer exist on the remote
function git-cleanup {
    git fetch -p
    git branch -vv | Select-String ': gone\]' | ForEach-Object {
        $branch = ($_ -split '\s+')[1]
        git branch -D $branch
    }
}

# --- Extra shortcuts ---
function which { param($cmd) (Get-Command $cmd -ErrorAction SilentlyContinue).Source }
function mkcd  { param($dir) New-Item -ItemType Directory -Path $dir -Force | Out-Null; Set-Location $dir }
# ===== END dev-setup =====

# ===== BEGIN nvm-node-yarn (manual — do not touch the block above) =====
# Added on 2026-07-16

# Switch the Node version + reactivate Yarn via Corepack in a single call
# (necessary because each version installed by nvm-windows is isolated:
# switching versions "forgets" corepack until it is reactivated)
function nvmu {
    param([Parameter(Mandatory)][string]$Version)
    nvm use $Version
    corepack enable | Out-Null
}

function nvmls { nvm list }

# Auto-detect .nvmrc when entering a folder and switch the Node version automatically
$global:__lastNvmrcPath = $null
function Invoke-NvmrcCheck {
    if ($PWD.Path -eq $global:__lastNvmrcPath) { return }
    $global:__lastNvmrcPath = $PWD.Path

    if (Test-Path .nvmrc) {
        $wanted = (Get-Content .nvmrc -Raw).Trim().TrimStart('v')
        $current = (nvm current) -replace 'v', ''
        if ($current -ne $wanted) {
            Write-Host "→ .nvmrc detected (v$wanted), switching Node version..." -ForegroundColor DarkGray
            nvmu $wanted
        }
    }
}

# Chain into the prompt already defined by oh-my-posh (do not overwrite it, only complement it)
$existingPrompt = $function:prompt
function prompt {
    Invoke-NvmrcCheck
    & $existingPrompt
}
# ===== END nvm-node-yarn =====