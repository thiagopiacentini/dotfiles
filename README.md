# dotfiles

Development environment settings for **Windows**.

## Stack

- **Shell:** PowerShell 7 + Oh My Posh (theme `atomic`) + Terminal-Icons
- **Editor:** VS Code
- **Terminal:** Windows Terminal
- **Font:** CaskaydiaCove Nerd Font
- **Languages:** TypeScript, React, Angular, Sass

## Structure

```
dotfiles/
├── bootstrap.ps1                            # Phase 0: system prerequisites
├── install.ps1                              # Phase 1: dev tools + $PROFILE + gitconfig
├── git/
│   └── .gitconfig                           # versioned git aliases and configs
├── powershell/
│   └── Microsoft.PowerShell_profile.ps1     # profile loaded by pwsh
├── docs/
│   └── cheatsheet.md                        # command reference
└── README.md
```

## Installation on a new machine

### 1. Install Git and clone

In the default **Windows PowerShell** (the one that ships with Windows):

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
winget install --id Git.Git -e --accept-source-agreements --accept-package-agreements
```

Git for Windows already includes **Git Bash** and the **Git Credential Manager** (GCM), which handles authentication without needing a manual PAT.

Close and reopen PowerShell so the PATH updates, then clone:

```powershell
git clone https://github.com/YOUR_USER/dotfiles.git C:\dev\dotfiles
```

The first time, Git Credential Manager opens a browser window to authenticate with GitHub. The credentials are saved in the Windows Credential Manager.

The path can be anything: `C:\dev\dotfiles`, `D:\projects\dotfiles`, `$HOME\dotfiles`. The scripts detect the path automatically via `$PSScriptRoot`.

### 2. Bootstrap — system prerequisites

Still in Windows PowerShell:

```powershell
cd C:\dev\dotfiles
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\bootstrap.ps1
```

Installs: Git, PowerShell 7, Windows Terminal, Oh My Posh (standalone version, not MSIX), VS Code, and the CaskaydiaCove Nerd Font.

Idempotent — it skips what is already installed.

### 3. Configure the Nerd Font

**Windows Terminal:** Settings → Defaults → Appearance → Font → `CaskaydiaCove Nerd Font`.

**VS Code:** `Ctrl+Shift+P` → `Preferences: Open User Settings (JSON)` → add:

```json
"terminal.integrated.fontFamily": "'CaskaydiaCove Nerd Font', Consolas, monospace"
```

### 4. Install — dev tools and configuration

Close Windows PowerShell and open **PowerShell 7** (`pwsh`):

```powershell
cd C:\dev\dotfiles
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\install.ps1
```

This does:

1. Installs fzf, zoxide, bat, eza, delta, ripgrep, lazygit, and the PowerShell modules (PSFzf, git-aliases, posh-git, Terminal-Icons)
2. Configures the global `.gitconfig` with an `[include]` pointing to the `git/.gitconfig` in this repo (aliases, delta, etc.)
3. Writes `$PROFILE` as a redirect pointing to the profile in this repo
4. Defines `$env:DOTFILES` as a permanent environment variable

### 5. Configure your Git identity

```powershell
git config --global user.name "Your Name"
git config --global user.email "you@example.com"
```

This lives in the global `~/.gitconfig` (personal, not versioned).

### 6. Finish

Close and reopen PowerShell 7. The Oh My Posh prompt should appear with the atomic theme, and all aliases (`gst`, `gco`, `ll`, `z`, etc.) will be ready.

## How it works

### `$PROFILE` redirect

The real PowerShell `$PROFILE` is just a single line that dot-sources the versioned profile from this repo:

```powershell
. "C:\dev\dotfiles\powershell\Microsoft.PowerShell_profile.ps1"
```

The path is written automatically by `install.ps1`. That way I can edit the profile here with Git without fighting OneDrive sync.

### `.gitconfig` redirect

The global `~/.gitconfig` includes the repo's `git/.gitconfig` via `[include]`:

```ini
[include]
    path = C:/dev/dotfiles/git/.gitconfig
```

Aliases and tool configs (delta, core.autocrlf) live in the repo. Personal data (`user.name`, `user.email`) stays only in the global config.

### Edit settings

```powershell
code $env:DOTFILES\powershell\Microsoft.PowerShell_profile.ps1
code $env:DOTFILES\git\.gitconfig
```

## Included tools

A full list of commands, aliases, and shortcuts is in [docs/cheatsheet.md](docs/cheatsheet.md).

---

**Authentication note:** Git Credential Manager handles HTTPS through the browser. If you prefer SSH, generate a key (`ssh-keygen -t ed25519`), add the public key on GitHub → Settings → SSH keys, and clone with `git@github.com:YOUR_USER/dotfiles.git`.