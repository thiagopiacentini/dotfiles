# =============================================================================
# install-dev-setup.ps1
# Setup de produtividade para PowerShell (Windows) — Thiago
#
# Uso:
#   1. Abra o PowerShell 7 (pwsh) como usuário normal (NÃO precisa de admin)
#   2. Permita execução do script nesta sessão:
#        Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
#   3. Rode:
#        .\install-dev-setup.ps1
#   4. Feche e reabra o PowerShell
#
# É idempotente: pode rodar de novo sem duplicar nada.
# =============================================================================

# ---------- Helpers de log ----------
function Write-Step($msg)    { Write-Host "==> $msg" -ForegroundColor Cyan }
function Write-Ok($msg)      { Write-Host "    OK: $msg" -ForegroundColor Green }
function Write-Skip($msg)    { Write-Host "    --: $msg" -ForegroundColor DarkGray }
function Write-Warn($msg)    { Write-Host "    !!: $msg" -ForegroundColor Yellow }
function Write-Err($msg)     { Write-Host "    XX: $msg" -ForegroundColor Red }

# ---------- Verifica winget ----------
Write-Step "Verificando winget"
if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
    Write-Err "winget nao encontrado. Instale pela Microsoft Store ('App Installer') e rode de novo."
    exit 1
}
Write-Ok "winget disponivel"

# ---------- Instala binarios via winget ----------
$wingetPackages = @(
    @{ Id = 'junegunn.fzf';              Nome = 'fzf' }
    @{ Id = 'ajeetdsouza.zoxide';        Nome = 'zoxide' }
    @{ Id = 'sharkdp.bat';               Nome = 'bat' }
    @{ Id = 'eza-community.eza';         Nome = 'eza' }
    @{ Id = 'dandavison.delta';          Nome = 'delta (git diff)' }
    @{ Id = 'BurntSushi.ripgrep.MSVC';   Nome = 'ripgrep' }
    @{ Id = 'JesseDuffield.lazygit';     Nome = 'lazygit' }
    @{ Id = 'GitHub.cli';                Nome = 'gh (GitHub CLI)' }
)

Write-Step "Instalando binarios (winget)"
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
        Write-Warn "$($pkg.Nome) falhou ou ja estava instalado por outro meio (codigo: $LASTEXITCODE)"
    }
}

# ---------- Atualiza PATH na sessao atual ----------
$env:Path = [Environment]::GetEnvironmentVariable("Path", "Machine") + ";" +
            [Environment]::GetEnvironmentVariable("Path", "User")

# ---------- Instala modulos PowerShell ----------
$psModules = @('PSFzf', 'git-aliases')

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

# ---------- Configura git para usar delta (opcional, mas vale a pena) ----------
Write-Step "Configurando git para usar delta como pager de diff"
if (Get-Command delta -ErrorAction SilentlyContinue) {
    git config --global core.pager "delta"
    git config --global interactive.diffFilter "delta --color-only"
    git config --global delta.navigate true
    git config --global delta.line-numbers true
    git config --global delta.syntax-theme "Monokai Extended"
    git config --global merge.conflictStyle "zdiff3"
    Write-Ok "delta configurado no .gitconfig global"
} else {
    Write-Warn "delta nao encontrado no PATH desta sessao. Configure manualmente apos reabrir o terminal."
}

# ---------- Backup e atualizacao do $PROFILE ----------
Write-Step "Atualizando `$PROFILE"

$profilePath = $PROFILE
$profileDir  = Split-Path $profilePath -Parent

if (-not (Test-Path $profileDir)) {
    New-Item -ItemType Directory -Path $profileDir -Force | Out-Null
}

if (Test-Path $profilePath) {
    $timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
    $backupPath = "$profilePath.bak-$timestamp"
    Copy-Item $profilePath $backupPath
    Write-Ok "Backup salvo em: $backupPath"
} else {
    New-Item -ItemType File -Path $profilePath -Force | Out-Null
    Write-Ok "Profile criado vazio em: $profilePath"
}

# Bloco demarcado (idempotente: detecta e substitui)
$blockStart = '# ===== BEGIN dev-setup (gerenciado - edite com cuidado) ====='
$blockEnd   = '# ===== END dev-setup ====='

$newBlock = @"
$blockStart
# Gerado em $(Get-Date -Format "yyyy-MM-dd HH:mm")
# Para remover: apague tudo entre BEGIN e END.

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

# --- Atalhos extras ---
function which { param(`$cmd) (Get-Command `$cmd -ErrorAction SilentlyContinue).Source }
function mkcd  { param(`$dir) New-Item -ItemType Directory -Path `$dir -Force | Out-Null; Set-Location `$dir }
$blockEnd
"@

$currentContent = Get-Content $profilePath -Raw -ErrorAction SilentlyContinue
if ($null -eq $currentContent) { $currentContent = "" }

if ($currentContent -match [regex]::Escape($blockStart)) {
    # Substitui bloco existente
    $pattern = "(?s)" + [regex]::Escape($blockStart) + ".*?" + [regex]::Escape($blockEnd)
    $updated = [regex]::Replace($currentContent, $pattern, $newBlock)
    Set-Content -Path $profilePath -Value $updated -NoNewline
    Write-Ok "Bloco dev-setup atualizado no profile (substituido)"
} else {
    # Adiciona bloco no final, preservando o que ja existia
    $separator = if ($currentContent.Length -gt 0 -and -not $currentContent.EndsWith("`n")) { "`r`n`r`n" } else { "`r`n" }
    Add-Content -Path $profilePath -Value ($separator + $newBlock)
    Write-Ok "Bloco dev-setup adicionado ao profile (conteudo anterior preservado)"
}

# ---------- Final ----------
Write-Host ""
Write-Host "=============================================================" -ForegroundColor Green
Write-Host " Setup concluido!" -ForegroundColor Green
Write-Host "=============================================================" -ForegroundColor Green
Write-Host ""
Write-Host " Proximos passos:" -ForegroundColor Cyan
Write-Host "   1. Feche e reabra o PowerShell (ou rode: . `$PROFILE)"
Write-Host "   2. Teste: Ctrl+R para busca fuzzy no historico"
Write-Host "   3. Teste: z <parte-do-nome> para pular de pasta"
Write-Host "   4. Teste: gst, gco main, glog (aliases git)"
Write-Host "   5. Teste: ll, lt (eza)"
Write-Host ""
Write-Host " Profile editado: $profilePath" -ForegroundColor DarkGray
Write-Host " Para reverter:  restaure o .bak-* gerado nesta pasta" -ForegroundColor DarkGray
Write-Host ""
