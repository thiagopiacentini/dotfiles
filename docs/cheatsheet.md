# Dev Setup — Cheatsheet

Referência rápida de tudo instalado no setup do PowerShell.

---

## Atalhos de teclado

| Tecla | O que faz |
|---|---|
| `Ctrl+R` | Busca fuzzy no histórico de comandos (fzf) |
| `Ctrl+T` | Busca fuzzy de arquivos no diretório atual |
| `Ctrl+C` | Cancela busca / comando |
| `Tab` | Menu de autocompletar (cicla entre opções) |
| `↑` / `↓` | Busca no histórico filtrando pelo que já foi digitado |
| `→` | Aceita a sugestão inline cinza |

**Dica fzf:** dentro do Ctrl+R, digita pedaços de qualquer parte do comando (ex: `eslint a11y`) — não precisa ser sequencial.

---

## Navegação — zoxide (`z`)

Substitui o `cd`. Aprende seus diretórios mais usados.

| Comando | O que faz |
|---|---|
| `z eslint` | Pula pro diretório que você mais usou contendo "eslint" |
| `z a11y essen` | Combina termos pra desambiguar |
| `z -` | Volta pro diretório anterior |
| `zi` | Abre seletor fuzzy interativo entre seus diretórios |
| `cd <pasta>` | `cd` normal ainda funciona (zoxide aprende a partir do uso) |

**Importante:** zoxide só "aprende" um diretório depois que você entrou nele pelo menos uma vez via `cd`.

---

## Git — aliases do módulo `git-aliases`

| Alias | Equivale a |
|---|---|
| `g` | `git` |
| `gst` | `git status` |
| `gco <branch>` | `git checkout <branch>` |
| `gcb <branch>` | `git checkout -b <branch>` (cria e troca) |
| `gaa` | `git add --all` |
| `ga <file>` | `git add <file>` |
| `gcm "msg"` | `git commit -m "msg"` |
| `gcam "msg"` | `git commit -a -m "msg"` |
| `gp` | `git push` |
| `gpf` | `git push --force-with-lease` |
| `gl` | `git pull` |
| `gf` | `git fetch` |
| `gfa` | `git fetch --all --prune` |
| `gb` | `git branch` |
| `gba` | `git branch -a` |
| `gbd <branch>` | `git branch -d <branch>` |
| `gd` | `git diff` |
| `gds` | `git diff --staged` |
| `gm <branch>` | `git merge <branch>` |
| `grb` | `git rebase` |
| `grbi` | `git rebase -i` |
| `gsta` | `git stash` |
| `gstp` | `git stash pop` |
| `gcp` | `git cherry-pick` |

Lista completa: <https://github.com/gluons/powershell-git-aliases>

---

## Git — funções customizadas (no profile)

| Comando | O que faz |
|---|---|
| `glog` | Log gráfico, uma linha por commit, todas as branches |
| `gwip` | Commit rápido de tudo com mensagem "wip" (sem hooks) |
| `gundo` | Desfaz o último commit, mantendo as mudanças staged |
| `gnuke` | **Cuidado:** descarta tudo (untracked + modificações) |

---

## Listagem — eza

Substitui `ls` / `dir`.

| Comando | O que faz |
|---|---|
| `ls` | Listagem básica com ícones |
| `ll` | Listagem detalhada (tamanho, data, permissões, status git) |
| `lt` | Árvore de 2 níveis, respeitando `.gitignore` |
| `eza --tree --level=3 src` | Árvore só da pasta `src`, 3 níveis |
| `eza -la --sort=modified` | Ordenado por data de modificação |

---

## Visualização de arquivos — bat

Substitui `cat` com syntax highlighting + paginação.

| Comando | O que faz |
|---|---|
| `bat package.json` | Mostra com cores e número de linha |
| `bat -p arquivo.js` | Modo "plain" (sem decoração) — bom pra pipe |
| `bat --list-themes` | Lista temas disponíveis |
| `bat -l json texto.txt` | Força destacar como JSON |

---

## Busca — ripgrep (`rg`)

Substitui `grep` / `Select-String`. Muito rápido em monorepos.

| Comando | O que faz |
|---|---|
| `rg "useState"` | Busca "useState" em todos os arquivos (recursivo) |
| `rg "aria-" -t tsx` | Busca só em arquivos `.tsx` |
| `rg -i "todo"` | Case-insensitive |
| `rg -l "import React"` | Lista só os nomes dos arquivos |
| `rg "x" --json` | Saída JSON pra processar com script |
| `rg "x" -A 3 -B 2` | Mostra 3 linhas depois e 2 antes do match |

Respeita `.gitignore` por padrão.

---

## Git visual — lazygit

TUI completa de git. Roda só `lazygit` na raiz do repo.

Dentro do lazygit, principais teclas:

| Tecla | O que faz |
|---|---|
| `Tab` | Alterna entre painéis (status, branches, commits, stash) |
| `Space` | Stage / unstage arquivo ou hunk |
| `c` | Commit |
| `P` | Push |
| `p` | Pull |
| `b` | Branches |
| `s` | Stash |
| `?` | Ajuda contextual |
| `q` | Sair |

Ótimo pra rebase interativo, resolver conflitos, stage parcial.

---

## GitHub CLI — `gh`

Tudo do GitHub no terminal.

| Comando | O que faz |
|---|---|
| `gh auth login` | Login (rode uma vez na vida) |
| `gh repo clone owner/repo` | Clona repo |
| `gh repo view --web` | Abre o repo atual no navegador |
| `gh pr create` | Cria PR a partir da branch atual |
| `gh pr list` | Lista PRs do repo |
| `gh pr view 42` | Detalhes do PR #42 |
| `gh pr checkout 42` | Faz checkout do PR #42 localmente |
| `gh issue list --assignee @me` | Suas issues atribuídas |
| `gh run list` | Status das últimas runs do Actions |
| `gh run watch` | Acompanha em tempo real a run mais recente |

---

## Git diff turbinado — delta

Já configurado no seu `.gitconfig` global. Não precisa rodar nada — só usar:

```powershell
git diff
git show HEAD
git log -p
```

Tudo sai com syntax highlighting, navegação por hunks (`n` / `N` dentro do pager), números de linha lado a lado.

---

## Utilitários no profile

| Comando | O que faz |
|---|---|
| `which <cmd>` | Mostra o caminho completo de um executável |
| `mkcd <pasta>` | Cria a pasta e já entra nela |

---

## Onde ver/editar o profile

```powershell
code $PROFILE             # abre no VS Code
notepad $PROFILE          # abre no Notepad
. $PROFILE                # recarrega sem reabrir o terminal
```

O bloco gerenciado fica entre:
```
# ===== BEGIN dev-setup =====
...
# ===== END dev-setup =====
```

Tudo fora desse bloco é seu (Oh My Posh + Terminal-Icons hoje).
