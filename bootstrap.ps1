# =============================================================================
# bootstrap.ps1
# Fase 0: instala pre-requisitos do sistema numa maquina Windows nova.
#
# Roda no Windows PowerShell 5.1 (o padrao do Windows) ou no PowerShell 7.
#
# Idempotente: pula o que ja esta instalado.
# =============================================================================

function Write-Step($msg) { Write-Host "==> $msg" -ForegroundColor Cyan }
function Write-Ok($msg)   { Write-Host "    OK: $msg" -ForegroundColor Green }
function Write-Skip($msg) { Write-Host "    --: $msg" -ForegroundColor DarkGray }
function Write-Warn($msg) { Write-Host "    !!: $msg" -ForegroundColor Yellow }
function Write-Err($msg)  { Write-Host "    XX: $msg" -ForegroundColor Red }

# ---------- winget ----------
Write-Step "Verificando winget"
if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
    Write-Err "winget nao encontrado."
    Write-Host "    Instale 'App Installer' pela Microsoft Store e rode de novo:"
    Write-Host "    https://apps.microsoft.com/detail/9nblggh4nns1"
    exit 1
}
Write-Ok "winget disponivel"

# ---------- Pacotes pre-requisito ----------
# Git.Git ja inclui o Git Bash e o Git Credential Manager.
$packages = @(
    @{ Id = 'Git.Git';                     Nome = 'Git (inclui Git Bash e Credential Manager)' }
    @{ Id = 'Microsoft.PowerShell';        Nome = 'PowerShell 7' }
    @{ Id = 'Microsoft.WindowsTerminal';   Nome = 'Windows Terminal' }
    @{ Id = 'JanDeDobbeleer.OhMyPosh';     Nome = 'Oh My Posh' }
    @{ Id = 'Microsoft.VisualStudioCode';  Nome = 'VS Code' }
)

Write-Step "Instalando pre-requisitos"
foreach ($pkg in $packages) {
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

# ---------- Atualiza PATH da sessao ----------
$env:Path = [Environment]::GetEnvironmentVariable("Path", "Machine") + ";" +
            [Environment]::GetEnvironmentVariable("Path", "User")

# ---------- Nerd Font ----------
Write-Step "Verificando Nerd Font (CaskaydiaCove)"
# Verifica em ambas as pastas de fontes do Windows:
#  - C:\Windows\Fonts                              (system-wide, precisa admin pra instalar)
#  - %LOCALAPPDATA%\Microsoft\Windows\Fonts        (por usuario, nao precisa admin)
$fontDirs = @(
    "$env:LOCALAPPDATA\Microsoft\Windows\Fonts",
    "C:\Windows\Fonts"
) | Where-Object { Test-Path $_ }

$existingFont = Get-ChildItem -Path $fontDirs -Filter "Caskaydia*NerdFont*.ttf" -ErrorAction SilentlyContinue |
                Select-Object -First 1

if ($existingFont) {
    Write-Skip "CaskaydiaCove Nerd Font ja instalada ($($existingFont.Directory))"
} elseif (Get-Command oh-my-posh -ErrorAction SilentlyContinue) {
    Write-Host "    instalando via oh-my-posh (pode demorar alguns segundos)..."
    # --headless = sem interface interativa (TUI)
    # Redireciona stderr pra pegar erros. Verifica $LASTEXITCODE de verdade.
    oh-my-posh font install CaskaydiaCove --headless 2>&1 | Out-Null
    if ($LASTEXITCODE -eq 0) {
        Write-Ok "Nerd Font instalada"
    } else {
        Write-Warn "oh-my-posh font install falhou (codigo $LASTEXITCODE)"
        Write-Warn "Fallback manual:"
        Write-Warn "  1. Baixe em https://www.nerdfonts.com/font-downloads (CaskaydiaCove)"
        Write-Warn "  2. Extraia e clique direito nos .ttf > Instalar"
    }
} else {
    Write-Warn "oh-my-posh ainda nao esta no PATH desta sessao."
    Write-Warn "Reabra o terminal e rode:"
    Write-Warn "  oh-my-posh font install CaskaydiaCove --headless"
}

# ---------- Final ----------
Write-Host ""
Write-Host "=============================================================" -ForegroundColor Green
Write-Host " Bootstrap concluido!" -ForegroundColor Green
Write-Host "=============================================================" -ForegroundColor Green
Write-Host ""
Write-Host " Proximos passos:" -ForegroundColor Cyan
Write-Host ""
Write-Host " 1. FECHE este terminal e abra o PowerShell 7 (pwsh)."
Write-Host ""
Write-Host " 2. Configure a Nerd Font no Windows Terminal e VS Code:"
Write-Host "    - Windows Terminal:  Settings > Defaults > Appearance > Font"
Write-Host "      => 'CaskaydiaCove Nerd Font'"
Write-Host "    - VS Code:  settings.json:"
Write-Host "      'terminal.integrated.fontFamily': `"'CaskaydiaCove Nerd Font', Consolas, monospace`""
Write-Host ""
Write-Host " 3. Volte pra pasta do repo e rode a fase 1:"
Write-Host "    cd <caminho-do-repo>"
Write-Host "    Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass"
Write-Host "    .\install.ps1"
Write-Host ""
