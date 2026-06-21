# dotfiles

Configurações de ambiente de desenvolvimento para Windows.

## Stack

- **Shell:** PowerShell 7 + Oh My Posh (tema `atomic`) + Terminal-Icons
- **Editor:** VS Code
- **Linguagens:** TypeScript, React, Angular, Sass

## Estrutura

```
dotfiles/
├── powershell/
│   ├── Microsoft.PowerShell_profile.ps1    # profile principal
│   └── install-dev-setup.ps1               # instalador das ferramentas
└── docs/
    └── cheatsheet.md                        # referência de comandos
```

## Instalação em máquina nova

1. Instale **PowerShell 7**, **git** e **Oh My Posh** (winget).
2. Clone este repo em `~/dotfiles`:
   ```powershell
   git clone https://github.com/<seu-user>/dotfiles.git $HOME\dotfiles
   ```
3. Rode o instalador de ferramentas:
   ```powershell
   cd $HOME\dotfiles\powershell
   Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
   .\install-dev-setup.ps1
   ```
4. Redirecione o `$PROFILE` para este repo:
   ```powershell
   '. "$HOME\dotfiles\powershell\Microsoft.PowerShell_profile.ps1"' | Set-Content $PROFILE
   ```
5. Feche e reabra o terminal.

## Como funciona o redirecionamento

O `$PROFILE` real do PowerShell (em `OneDrive\Documentos\PowerShell\`) é apenas
uma linha que dá *dot-source* no profile versionado deste repo. Assim posso
editar o profile aqui, com Git, sem brigar com a sincronização do OneDrive.

## Ferramentas incluídas

Lista completa de comandos e atalhos em [docs/cheatsheet.md](docs/cheatsheet.md).