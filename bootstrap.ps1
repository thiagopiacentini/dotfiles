# =============================================================================
# bootstrap.ps1
# Fase 0: instala pre-requisitos do sistema numa maquina Windows nova.
#
# Roda no Windows PowerShell 5.1 (o padrao do Windows) ou no PowerShell 7.
# Ordem tipica na maquina nova:
#   1. Windows PowerShell:
#        Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
#        winget install --id GitHub.cli -e
#        gh auth login
#        gh repo clone SEU_USER/dotfiles C:\onde-quiser\dotfiles
#   2. cd para o repo e roda: .\bootstrap.ps1
#   3. Fecha e abre o PowerShell 7 (pwsh)
#   4. Volta pro repo e roda: .\install.ps1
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
$packages = @(
    @{ Id = 'Git.Git';                     Nome = 'Git' }
    @{ Id = 'GitHub.cli';                  Nome = 'GitHub CLI (gh)' }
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
Write-Step "Instalando Nerd Font (CaskaydiaCove) via Oh My Posh"
if (Get-Command oh-my-posh -ErrorAction SilentlyContinue) {
    $fontDir = "$env:LOCALAPPDATA\Microsoft\Windows\Fonts"
    $hasFont = Test-Path $fontDir -PathType Container
    $alreadyInstalled = $hasFont -and (Get-ChildItem $fontDir -Filter "Caskaydia*NerdFont*.ttf" -ErrorAction SilentlyContinue)
    if ($alreadyInstalled) {
        Write-Skip "CaskaydiaCove Nerd Font ja instalada"
    } else {
        try {
            oh-my-posh font install CaskaydiaCove --user
            Write-Ok "Nerd Font instalada"
        } catch {
            Write-Warn "Falha ao instalar Nerd Font: $($_.Exception.Message)"
            Write-Warn "Depois rode: oh-my-posh font install CaskaydiaCove --user"
        }
    }
} else {
    Write-Warn "oh-my-posh ainda nao esta no PATH. Reabra o terminal e rode:"
    Write-Warn "  oh-my-posh font install CaskaydiaCove --user"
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
