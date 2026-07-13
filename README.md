# dotfiles

Configurações de ambiente de desenvolvimento para Windows.

## Stack

- **Shell:** PowerShell 7 + Oh My Posh (tema `atomic`) + Terminal-Icons
- **Editor:** VS Code
- **Terminal:** Windows Terminal
- **Fonte:** CaskaydiaCove Nerd Font
- **Linguagens:** TypeScript, React, Angular, Sass

## Estrutura

```
dotfiles/
├── bootstrap.ps1                            # Fase 0: pré-requisitos do sistema
├── install.ps1                              # Fase 1: ferramentas de dev + $PROFILE
├── powershell/
│   └── Microsoft.PowerShell_profile.ps1     # profile carregado pelo pwsh
├── docs/
│   └── cheatsheet.md                        # referência de comandos
└── README.md
```

## Instalação em máquina nova

O repositório é privado, então os passos são:

### 1. Instalar Git e clonar

No **Windows PowerShell** padrão (o que já vem no Windows):

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
winget install --id Git.Git -e --accept-source-agreements --accept-package-agreements
```

O Git for Windows já vem com o **Git Bash** e o **Git Credential Manager** (GCM), que cuida da autenticação sem precisar de PAT manual.

Feche e reabra o PowerShell (pra o PATH atualizar) e clone. Escolha o caminho onde preferir — pode ser qualquer lugar:

```powershell
git clone https://github.com/SEU_USER/dotfiles.git C:\dev\dotfiles
```

Na primeira vez, o Git Credential Manager abre uma janela do navegador para você autenticar no GitHub. As credenciais ficam salvas no Windows Credential Manager e os próximos `clone`/`push`/`pull` não pedem mais nada.

Exemplos válidos de caminho: `C:\dev\dotfiles`, `D:\projetos\dotfiles`, `$HOME\dotfiles`. Os scripts detectam o path automaticamente via `$PSScriptRoot`.

### 2. Bootstrap — pré-requisitos do sistema

Ainda no Windows PowerShell:

```powershell
cd C:\dev\dotfiles          # substitua pelo path onde clonou
.\bootstrap.ps1
```

Instala: PowerShell 7, Windows Terminal, Oh My Posh, VS Code, CaskaydiaCove Nerd Font. Idempotente — pula o que já existir.

### 3. Configurar a Nerd Font

**Windows Terminal:** Settings → Defaults → Appearance → Font → `CaskaydiaCove Nerd Font`.

**VS Code:** abrir o `settings.json` (`Ctrl+Shift+P` → `Preferences: Open User Settings (JSON)`) e adicionar:

```json
"terminal.integrated.fontFamily": "'CaskaydiaCove Nerd Font', Consolas, monospace"
```

### 4. Install — ferramentas de dev + `$PROFILE`

Feche o Windows PowerShell e abra o **PowerShell 7** (`pwsh`). Volte pra pasta do repo:

```powershell
cd C:\dev\dotfiles          # o mesmo path do passo 1
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\install.ps1
```

Isso faz três coisas:

1. Instala fzf, zoxide, bat, eza, delta, ripgrep, lazygit e os módulos PowerShell (PSFzf, git-aliases, posh-git, Terminal-Icons)
2. Configura o `.gitconfig` global para usar delta como pager
3. Escreve o `$PROFILE` como um redirect apontando pro profile deste repo, e define `$env:DOTFILES` como variável de ambiente permanente

### 5. Finalizar

Feche o PowerShell 7 e abra de novo. O prompt do Oh My Posh deve aparecer com o tema atomic, e todos os aliases (`gst`, `gco`, `ll`, `z`, etc) prontos.

## Como funciona o redirecionamento

O `$PROFILE` real do PowerShell fica em `OneDrive\Documentos\PowerShell\Microsoft.PowerShell_profile.ps1` (padrão do Windows quando o OneDrive sincroniza a pasta Documentos). Esse arquivo é apenas duas linhas que dão *dot-source* no profile deste repo:

```powershell
# Dotfiles redirect
. "C:\dev\dotfiles\powershell\Microsoft.PowerShell_profile.ps1"
```

O path é escrito automaticamente pelo `install.ps1` — o mesmo path onde você clonou o repo. Assim posso editar o profile aqui, com Git, sem brigar com a sincronização do OneDrive, e o repo pode viver em qualquer disco/pasta.

Para editar o profile a qualquer momento:

```powershell
code $env:DOTFILES\powershell\Microsoft.PowerShell_profile.ps1
```

## Ferramentas incluídas

Lista completa de comandos, aliases e atalhos em [docs/cheatsheet.md](docs/cheatsheet.md).

---

**Nota sobre autenticação:** o Git Credential Manager cobre HTTPS + PAT via navegador. Se preferir SSH, gere a chave (`ssh-keygen -t ed25519`), adicione a pública em GitHub → Settings → SSH keys, e clone com `git@github.com:SEU_USER/dotfiles.git`.
