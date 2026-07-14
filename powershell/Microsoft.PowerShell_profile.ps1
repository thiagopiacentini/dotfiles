oh-my-posh init pwsh --config "$env:POSH_THEMES_PATH/atomic.omp.json" | Invoke-Expression
Import-Module -Name Terminal-Icons


# ===== BEGIN dev-setup (gerenciado - edite com cuidado) =====
# Gerado em 2026-06-21 22:05
# Para remover: apague tudo entre BEGIN e END.

# Meus atalhos
# Atalho pro profile
function profile { code "$env:DOTFILES\powershell\Microsoft.PowerShell_profile.ps1" }

# Navegacao rapida
function ws { Set-Location 'D:\workspace' }

# Versao com argumento — entra na pasta dentro do workspace
function cdws {
    param([string]$pasta)
    Set-Location (Join-Path 'D:\workspace' $pasta)
}
# uso: cdws eslint-plugin-a11y-essentials

# --- PSReadLine: melhor autocomplete e historico ---
Set-PSReadLineOption -PredictionSource HistoryAndPlugin
Set-PSReadLineOption -PredictionViewStyle ListView
Set-PSReadLineOption -EditMode Windows
Set-PSReadLineKeyHandler -Key Tab -Function MenuComplete
Set-PSReadLineKeyHandler -Key UpArrow -Function HistorySearchBackward
Set-PSReadLineKeyHandler -Key DownArrow -Function HistorySearchForward

# --- PSFzf: Ctrl+R = busca fuzzy no historico, Ctrl+T = busca arquivos ---
if (Get-Module -ListAvailable -Name PSFzf) {
    Import-Module PSFzf
    Set-PsFzfOption -PSReadlineChordProvider 'Ctrl+t' -PSReadlineChordReverseHistory 'Ctrl+r'
}

# --- git-aliases: gco, gst, gp, gl, gaa, gcm, gcb, etc (estilo oh-my-zsh) ---
if (Get-Module -ListAvailable -Name git-aliases) {
    Import-Module git-aliases -DisableNameChecking
}

# Tab completion para git, docker, kubectl, helm, aws, az, gcloud, terraform, etc
if (Get-Module -ListAvailable -Name posh-git) {
    Import-Module posh-git
}

# --- zoxide: 'z <parte-do-nome>' pula pro diretorio que voce mais usa ---
if (Get-Command zoxide -ErrorAction SilentlyContinue) {
    Invoke-Expression (& { (zoxide init powershell | Out-String) })
}

# --- eza: ls moderno com cores e icones ---
if (Get-Command eza -ErrorAction SilentlyContinue) {
    function ll { eza -la --icons --git --group-directories-first @args }
    function lt { eza --tree --icons --level=2 --git-ignore @args }
    function ls { eza --icons --group-directories-first @args }
}

# --- Funcoes git customizadas (complementam o git-aliases) ---
function glog  { git log --oneline --graph --decorate --all }
function gwip  { git add -A; git commit -m "wip" --no-verify }
function gundo { git reset --soft HEAD~1 }
function gnuke { git clean -fd; git reset --hard }

# remove branches locais que nao existem mais no remoto
function git-cleanup {
    git fetch -p
    git branch -vv | Select-String ': gone\]' | ForEach-Object {
        $branch = ($_ -split '\s+')[1]
        git branch -D $branch
    }
}

# --- Atalhos extras ---
function which { param($cmd) (Get-Command $cmd -ErrorAction SilentlyContinue).Source }
function mkcd  { param($dir) New-Item -ItemType Directory -Path $dir -Force | Out-Null; Set-Location $dir }
# ===== END dev-setup =====
