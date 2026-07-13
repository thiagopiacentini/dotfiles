# =============================================================================
# install.ps1
# Fase 1: instala ferramentas de dev e configura o PowerShell + git
# pra usar este repo como fonte da verdade.
#
# Pre-requisitos: bootstrap.ps1 rodado antes (Git, PS7, OMP, VS Code).
# Execute a partir do PowerShell 7 (pwsh), da raiz do repo.
#
# Uso:
#   Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
#   .\install.ps1
#
# Idempotente: pode rodar varias vezes sem quebrar nada.
#
# Portabilidade: detecta seu proprio path via $PSScriptRoot.
# =============================================================================

function Write-Step($msg) { Write-Host "==> $msg" -ForegroundColor Cyan }
function Write-Ok($msg)   { Write-Host "    OK: $msg" -ForegroundColor Green }
function Write-Skip($msg) { Write-Host "    --: $msg" -ForegroundColor DarkGray }
function Write-Warn($msg) { Write-Host "    !!: $msg" -ForegroundColor Yellow }
function Write-Err($msg)  { Write-Host "    XX: $msg" -ForegroundColor Red }

# ---------- Detecta path do repo ----------
$dotfilesRoot = $PSScriptRoot
if (-not $dotfilesRoot) {
    Write-Err "Nao consegui detectar o path do script."
    Write-Err "Rode via caminho completo ou entre na pasta primeiro."
    exit 1
}

$profileSource = Join-Path $dotfilesRoot 'powershell\Microsoft.PowerShell_profile.ps1'
$gitconfigSource = Join-Path $dotfilesRoot 'git\.gitconfig'

if (-not (Test-Path $profileSource)) {
    Write-Err "Profile nao encontrado em: $profileSource"
    Write-Err "Voce esta na raiz do repo dotfiles?"
    exit 1
}
Write-Step "Repo detectado em: $dotfilesRoot"

# ---------- winget ----------
Write-Step "Verificando winget"
if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
    Write-Err "winget nao encontrado. Rode o bootstrap.ps1 primeiro."
    exit 1
}
Write-Ok "winget disponivel"

# ---------- Ferramentas via winget ----------
$wingetPackages = @(
    @{ Id = 'junegunn.fzf';              Nome = 'fzf' }
    @{ Id = 'ajeetdsouza.zoxide';        Nome = 'zoxide' }
    @{ Id = 'sharkdp.bat';               Nome = 'bat' }
    @{ Id = 'eza-community.eza';         Nome = 'eza' }
    @{ Id = 'dandavison.delta';          Nome = 'delta (git diff)' }
    @{ Id = 'BurntSushi.ripgrep.MSVC';   Nome = 'ripgrep' }
    @{ Id = 'JesseDuffield.lazygit';     Nome = 'lazygit' }
)

Write-Step "Instalando ferramentas (winget)"
foreach ($pkg in $wingetPackages) {
    $installed = winget list --id $pkg.Id -e 2>$null | Select-String $pkg.Id
    if ($installed) {
        Write-Skip "$($pkg.Nome) ja instalado"
        continue
    }
    Write-Host "    instalando $($pkg.Nome)..."
    winget install --id $pkg.Id -e --accept-source-agreements --accept-package-agreements --silent | Out-Null
    if ($LASTEXITCODE -eq 0) {
        Write-Ok "$($pkg.Nome) instalado"
    } else {
        Write-Warn "$($pkg.Nome) retornou codigo $LASTEXITCODE"
    }
}

# Atualiza PATH da sessao
$env:Path = [Environment]::GetEnvironmentVariable("Path", "Machine") + ";" +
            [Environment]::GetEnvironmentVariable("Path", "User")

# ---------- Modulos PowerShell ----------
$psModules = @('PSFzf', 'git-aliases', 'posh-git', 'Terminal-Icons')

Write-Step "Instalando modulos PowerShell"
foreach ($mod in $psModules) {
    if (Get-Module -ListAvailable -Name $mod) {
        Write-Skip "$mod ja instalado"
        continue
    }
    try {
        Install-Module -Name $mod -Scope CurrentUser -Force -AllowClobber -ErrorAction Stop
        Write-Ok "$mod instalado"
    } catch {
        Write-Err "$mod falhou: $($_.Exception.Message)"
    }
}

# ---------- Configura git: [include] apontando pro .gitconfig do repo ----------
Write-Step "Configurando .gitconfig global (include do repo)"
if (Test-Path $gitconfigSource) {
    # Git aceita forward slashes em qualquer plataforma — mais seguro que backslash
    $gitconfigSourcePosix = $gitconfigSource.Replace('\', '/')

    # Remove include anterior apontando pra outro dotfiles/git/.gitconfig
    # (se voce moveu o repo, o path antigo fica orfao — limpa)
    $currentIncludes = git config --global --get-all include.path 2>$null
    if ($currentIncludes) {
        foreach ($inc in $currentIncludes) {
            if ($inc -match 'dotfiles/git/\.gitconfig$' -and $inc -ne $gitconfigSourcePosix) {
                git config --global --unset-all include.path $inc 2>$null | Out-Null
                Write-Skip "Removido include obsoleto: $inc"
            }
        }
    }

    # Adiciona o include atual (idempotente: git nao duplica se ja existir igual)
    $alreadyIncluded = git config --global --get-all include.path 2>$null | Where-Object { $_ -eq $gitconfigSourcePosix }
    if ($alreadyIncluded) {
        Write-Skip "include ja aponta pra $gitconfigSourcePosix"
    } else {
        git config --global --add include.path $gitconfigSourcePosix
        Write-Ok "~/.gitconfig agora inclui $gitconfigSourcePosix"
    }
} else {
    Write-Warn "$gitconfigSource nao encontrado — pulando include"
}

# ---------- $env:DOTFILES permanente ----------
Write-Step "Definindo `$env:DOTFILES = $dotfilesRoot"
[Environment]::SetEnvironmentVariable("DOTFILES", $dotfilesRoot, "User")
$env:DOTFILES = $dotfilesRoot
Write-Ok "Variavel de ambiente `$env:DOTFILES persistida no perfil do usuario"

# ---------- $PROFILE como redirect ----------
Write-Step "Configurando `$PROFILE"
$profileDir = Split-Path $PROFILE -Parent
if (-not (Test-Path $profileDir)) {
    New-Item -ItemType Directory -Path $profileDir -Force | Out-Null
}

$existing = if (Test-Path $PROFILE) { Get-Content $PROFILE -Raw -ErrorAction SilentlyContinue } else { "" }

if ($existing -match [regex]::Escape($profileSource)) {
    Write-Skip "`$PROFILE ja aponta para este repo"
} else {
    if (Test-Path $PROFILE) {
        $ts = Get-Date -Format "yyyyMMdd-HHmmss"
        $bak = "$PROFILE.bak-$ts"
        Copy-Item $PROFILE $bak
        Write-Ok "Backup do `$PROFILE anterior: $bak"
    }

    $redirectContent = @"
# Dotfiles redirect (gerado por install.ps1)
# Para editar o profile de verdade:
#   code `$env:DOTFILES\powershell\Microsoft.PowerShell_profile.ps1
. "$profileSource"
"@
    Set-Content -Path $PROFILE -Value $redirectContent -NoNewline
    Write-Ok "`$PROFILE agora carrega: $profileSource"
}

# ---------- Verifica user.name e user.email ----------
Write-Step "Verificando identidade do git (user.name / user.email)"
$userName = git config --global user.name 2>$null
$userEmail = git config --global user.email 2>$null

if ($userName -and $userEmail) {
    Write-Ok "user.name = $userName"
    Write-Ok "user.email = $userEmail"
} else {
    Write-Warn "user.name ou user.email nao configurados globalmente."
    Write-Warn "Configure agora com:"
    Write-Warn "  git config --global user.name  `"Seu Nome`""
    Write-Warn "  git config --global user.email `"voce@exemplo.com`""
    Write-Warn "(Isso resolve o `CONFIG NOT FOUND` que aparece no prompt do Oh My Posh)"
}

# ---------- Final ----------
Write-Host ""
Write-Host "=============================================================" -ForegroundColor Green
Write-Host " Instalacao concluida!" -ForegroundColor Green
Write-Host "=============================================================" -ForegroundColor Green
Write-Host ""
Write-Host " Proximos passos:" -ForegroundColor Cyan
Write-Host "   1. Feche e reabra o PowerShell 7"
Write-Host "   2. Teste alias do git:      git st, git fa, git lg"
Write-Host "   3. Teste alias do shell:    gst, gco, ll, Ctrl+R, z <pasta>"
Write-Host ""
Write-Host " Referencias:" -ForegroundColor Cyan
Write-Host "   Repo:              $dotfilesRoot"
Write-Host "   Variavel:          `$env:DOTFILES = `"$dotfilesRoot`""
Write-Host "   Editar profile:    code `$env:DOTFILES\powershell\Microsoft.PowerShell_profile.ps1"
Write-Host "   Editar gitconfig:  code `$env:DOTFILES\git\.gitconfig"
Write-Host ""
