oh-my-posh init pwsh --config "$env:POSH_THEMES_PATH/atomic.omp.json" | Invoke-Expression
Import-Module -Name Terminal-Icons


# ===== BEGIN dev-setup (gerenciado - edite com cuidado) =====
# Gerado em 2026-06-21 22:05
# Para remover: apague tudo entre BEGIN e END.

# Meus atalhos
# Atalho pro profile
function profile { code "$env:DOTFILES\powershell\Microsoft.PowerShell_profile.ps1" }

# Navegacao rapida
function ws { Set-Location 'C:\Users\thiag\workspace' }

# Versao com argumento — entra na pasta dentro do workspace
function cdws {
    param([string]$pasta)
    Set-Location (Join-Path 'C:\Users\thiag\workspace' $pasta)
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

# ===== BEGIN nvm-node-yarn (manual - nao mexer no bloco acima) =====
# Adicionado em 2026-07-16

$global:__nvmRoot = "C:\Users\thiag\AppData\Local\nvm"

# Resolve o caminho completo da versao instalada a partir de um prefixo (ex: "24" -> "v24.18.0")
function Resolve-NvmDir {
    param([string]$Version)
    Get-ChildItem $global:__nvmRoot -Directory |
        Where-Object { $_.Name -match "^v$Version(\.|$)" } |
        Select-Object -First 1 -ExpandProperty FullName
}

# Troca versao do Node manipulando PATH diretamente (sem chamar nvm use, que trava)
# Tambem reativa o Yarn via Corepack (necessario pq cada versao instalada pelo
# nvm-windows eh isolada: trocar de versao "esquece" o corepack ate reativar)
function nvmu {
    param([Parameter(Mandatory)][string]$Version)

    $nodeDir = Resolve-NvmDir $Version

    if (-not $nodeDir) {
        Write-Host "⚠ Node v$Version nao instalado. Rode: nvm install $Version" -ForegroundColor Yellow
        return
    }

    # Remove entradas antigas de node do PATH da sessao
    $env:PATH = ($env:PATH -split ';' | Where-Object {
        $_ -notmatch [regex]::Escape($global:__nvmRoot) -and $_ -notmatch 'nodejs'
    }) -join ';'

    # Injeta a versao certa na frente do PATH
    $env:PATH = "$nodeDir;$env:PATH"

    corepack enable | Out-Null
    Write-Host "✓ Node $(node --version)" -ForegroundColor Green
}

function nvmls { nvm list }

# Auto-detecta .nvmrc ao entrar numa pasta e troca a versao do Node sozinho
$global:__lastNvmrcPath = $null
function Invoke-NvmrcCheck {
    if ($PWD.Path -eq $global:__lastNvmrcPath) { return }
    $global:__lastNvmrcPath = $PWD.Path

    if (Test-Path .nvmrc) {
        $wanted = (Get-Content .nvmrc -Raw).Trim().TrimStart('v')
        $current = (node --version 2>$null) -replace 'v', ''

        if ($current -notmatch "^$wanted(\.|$)") {
            $nodeDir = Resolve-NvmDir $wanted

            if ($nodeDir) {
                Write-Host "→ .nvmrc detectado (v$wanted), trocando versao do Node..." -ForegroundColor DarkGray
                nvmu $wanted
            } else {
                Write-Host "⚠ Node v$wanted nao instalado. Rode: nvm install $wanted" -ForegroundColor Yellow
            }
        }
    }
}

# Encadeia no prompt ja definido pelo oh-my-posh (nao sobrescreve, so complementa)
$existingPrompt = $function:prompt
function prompt {
    Invoke-NvmrcCheck
    & $existingPrompt
}
# ===== END nvm-node-yarn =====
