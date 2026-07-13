# =============================================================================
# install.ps1
# Fase 1: instala ferramentas de dev e configura o $PROFILE do PowerShell
# apontando pro profile versionado neste repo.
#
# Pre-requisitos: bootstrap.ps1 rodado antes (Git, PS7, OMP, VS Code, gh).
# Execute a partir do PowerShell 7 (pwsh), da raiz do repo.
#
# Uso:
#   Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
#   .\install.ps1
#
# Idempotente: pode rodar varias vezes sem quebrar nada.
#
# Portabilidade: detecta seu proprio path via $PSScriptRoot, entao funciona
# independente de onde o repo foi clonado (C:, D:, dentro ou fora de Documents,
# etc). Salva o path como $env:DOTFILES pra referencia global.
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

# ---------- Configura git com delta ----------
Write-Step "Configurando delta como pager do git"
if (Get-Command delta -ErrorAction SilentlyContinue) {
    git config --global core.pager "delta"
    git config --global interactive.diffFilter "delta --color-only"
    git config --global delta.navigate true
    git config --global delta.line-numbers true
    git config --global delta.syntax-theme "Monokai Extended"
    git config --global merge.conflictStyle "zdiff3"
    Write-Ok "delta configurado no .gitconfig global"
} else {
    Write-Warn "delta nao encontrado no PATH desta sessao. Reabra o terminal e configure depois."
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

$redirectMarker = 'Dotfiles redirect'
$existing = if (Test-Path $PROFILE) { Get-Content $PROFILE -Raw -ErrorAction SilentlyContinue } else { "" }

# Se o profile atual ja aponta pra ESTE repo especifico, pula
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
# $redirectMarker (gerado por install.ps1)
# Para editar o profile de verdade:
#   code `$env:DOTFILES\powershell\Microsoft.PowerShell_profile.ps1
. "$profileSource"
"@
    Set-Content -Path $PROFILE -Value $redirectContent -NoNewline
    Write-Ok "`$PROFILE agora carrega: $profileSource"
}

# ---------- Final ----------
Write-Host ""
Write-Host "=============================================================" -ForegroundColor Green
Write-Host " Instalacao concluida!" -ForegroundColor Green
Write-Host "=============================================================" -ForegroundColor Green
Write-Host ""
Write-Host " Proximos passos:" -ForegroundColor Cyan
Write-Host "   1. Feche e reabra o PowerShell 7"
Write-Host "   2. Teste: gst, ll, Ctrl+R, z <pasta>"
Write-Host ""
Write-Host " Referencias:" -ForegroundColor Cyan
Write-Host "   Repo:              $dotfilesRoot"
Write-Host "   Variavel:          `$env:DOTFILES = `"$dotfilesRoot`""
Write-Host "   Editar profile:    code `$env:DOTFILES\powershell\Microsoft.PowerShell_profile.ps1"
Write-Host ""
