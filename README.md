# dotfiles

Configurações de ambiente de desenvolvimento para **Windows**.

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
├── install.ps1                              # Fase 1: ferramentas de dev + $PROFILE + gitconfig
├── git/
│   └── .gitconfig                           # aliases e configs git versionados
├── powershell/
│   └── Microsoft.PowerShell_profile.ps1     # profile carregado pelo pwsh
├── docs/
│   └── cheatsheet.md                        # referência de comandos
└── README.md
```

## Instalação em máquina nova

### 1. Instalar Git e clonar

No **Windows PowerShell** padrão (o que já vem no Windows):

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
winget install --id Git.Git -e --accept-source-agreements --accept-package-agreements
```

O Git for Windows já vem com o **Git Bash** e o **Git Credential Manager** (GCM), que cuida da autenticação sem precisar de PAT manual.

Feche e reabra o PowerShell (pra o PATH atualizar) e clone:

```powershell
git clone https://github.com/SEU_USER/dotfiles.git C:\dev\dotfiles
```

Na primeira vez, o Git Credential Manager abre uma janela do navegador para autenticar no GitHub. As credenciais ficam salvas no Windows Credential Manager.

O caminho pode ser qualquer um: `C:\dev\dotfiles`, `D:\projetos\dotfiles`, `$HOME\dotfiles`. Os scripts detectam o path automaticamente via `$PSScriptRoot`.

### 2. Bootstrap — pré-requisitos do sistema

Ainda no Windows PowerShell:

```powershell
cd C:\dev\dotfiles
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\bootstrap.ps1
```

Instala: Git, PowerShell 7, Windows Terminal, Oh My Posh (versão standalone, não MSIX), VS Code, CaskaydiaCove Nerd Font.

Idempotente — pula o que já existir.

### 3. Configurar a Nerd Font

**Windows Terminal:** Settings → Defaults → Appearance → Font → `CaskaydiaCove Nerd Font`.

**VS Code:** `Ctrl+Shift+P` → `Preferences: Open User Settings (JSON)` → adicionar:

```json
"terminal.integrated.fontFamily": "'CaskaydiaCove Nerd Font', Consolas, monospace"
```

### 4. Install — ferramentas de dev + configuração

Feche o Windows PowerShell e abra o **PowerShell 7** (`pwsh`):

```powershell
cd C:\dev\dotfiles
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\install.ps1
```

Isso faz:

1. Instala fzf, zoxide, bat, eza, delta, ripgrep, lazygit e os módulos PowerShell (PSFzf, git-aliases, posh-git, Terminal-Icons)
2. Configura o `.gitconfig` global com `[include]` apontando pro `git/.gitconfig` deste repo (aliases, delta, etc)
3. Escreve o `$PROFILE` como redirect apontando pro profile deste repo
4. Define `$env:DOTFILES` como variável de ambiente permanente

### 5. Configurar identidade do git

```powershell
git config --global user.name "Seu Nome"
git config --global user.email "seu@email.com"
```

Isso fica no `~/.gitconfig` global (pessoal, não versionado).

### 6. Finalizar

Feche e reabra o PowerShell 7. O prompt do Oh My Posh deve aparecer com o tema atomic, e todos os aliases (`gst`, `gco`, `ll`, `z`, etc) prontos.

## Como funciona

### Redirecionamento do `$PROFILE`

O `$PROFILE` real do PowerShell é apenas uma linha que dá *dot-source* no profile versionado deste repo:

```powershell
. "C:\dev\dotfiles\powershell\Microsoft.PowerShell_profile.ps1"
```

O path é escrito automaticamente pelo `install.ps1`. Assim posso editar o profile aqui, com Git, sem brigar com a sincronização do OneDrive.

### Redirecionamento do `.gitconfig`

O `~/.gitconfig` global inclui o `git/.gitconfig` deste repo via `[include]`:

```ini
[include]
    path = C:/dev/dotfiles/git/.gitconfig
```

Aliases e configs de ferramentas (delta, core.autocrlf) ficam versionados no repo. Dados pessoais (`user.name`, `user.email`) ficam só no global.

### Editar configurações

```powershell
code $env:DOTFILES\powershell\Microsoft.PowerShell_profile.ps1
code $env:DOTFILES\git\.gitconfig
```

## Ferramentas incluídas

Lista completa de comandos, aliases e atalhos em [docs/cheatsheet.md](docs/cheatsheet.md).

---

**Nota sobre autenticação:** o Git Credential Manager cobre HTTPS via navegador. Se preferir SSH, gere a chave (`ssh-keygen -t ed25519`), adicione a pública em GitHub → Settings → SSH keys, e clone com `git@github.com:SEU_USER/dotfiles.git`.