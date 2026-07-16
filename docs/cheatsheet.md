# Dev Setup — Cheatsheet

Quick reference for everything installed in the PowerShell setup (Windows).

---

## Keyboard shortcuts

| Key | What it does |
|---|---|
| `Ctrl+R` | Fuzzy search in command history (fzf) |
| `Ctrl+T` | Fuzzy file search in the current directory |
| `Ctrl+C` | Cancel search / command |
| `Tab` | Autocomplete menu (cycles through options) |
| `↑` / `↓` | Search history while filtering what you already typed |
| `→` | Accept the gray inline suggestion |

**fzf tip:** inside Ctrl+R, type fragments from any part of the command (for example `eslint a11y`) — no sequential order is required.

---

## Navigation — zoxide (`z`)

Replaces `cd`. Learns your most-used directories.

| Command | What it does |
|---|---|
| `z eslint` | Jumps to the directory you use most that contains "eslint" |
| `z a11y essen` | Combines terms to disambiguate |
| `z -` | Returns to the previous directory |
| `zi` | Opens an interactive fuzzy selector between your directories |
| `cd <folder>` | Normal `cd` still works (zoxide learns from usage) |

**Important:** zoxide only "learns" a directory after you have entered it at least once via `cd`.

---

## Git — aliases from the `git-aliases` module

| Alias | Equivalent to |
|---|---|
| `g` | `git` |
| `gst` | `git status` |
| `gco <branch>` | `git checkout <branch>` |
| `gcb <branch>` | `git checkout -b <branch>` (creates and switches) |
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

Full list: <https://github.com/gluons/powershell-git-aliases>

---

## Git — custom functions (in the profile)

| Command | What it does |
|---|---|
| `glog` | Graph log, one line per commit, all branches |
| `gwip` | Quick commit of everything with the message "wip" (without hooks) |
| `gundo` | Undo the last commit while keeping changes staged |
| `gnuke` | **Caution:** discard everything (untracked files + changes) |

---

## Listing — eza

Replaces `ls` / `dir`.

| Command | What it does |
|---|---|
| `ls` | Basic listing with icons |
| `ll` | Detailed listing (size, date, permissions, git status) |
| `lt` | 2-level tree, respecting `.gitignore` |
| `eza --tree --level=3 src` | Tree for the `src` folder only, 3 levels |
| `eza -la --sort=modified` | Sorted by modification date |

---

## File viewing — bat

Replaces `cat` with syntax highlighting and pagination.

| Command | What it does |
|---|---|
| `bat package.json` | Show with colors and line numbers |
| `bat -p file.js` | Plain mode (no decoration) — good for piping |
| `bat --list-themes` | List available themes |
| `bat -l json file.txt` | Force highlighting as JSON |

---

## Search — ripgrep (`rg`)

Replaces `grep` / `Select-String`. Very fast in monorepos.

| Command | What it does |
|---|---|
| `rg "useState"` | Search for "useState" in all files (recursively) |
| `rg "aria-" -t tsx` | Search only in `.tsx` files |
| `rg -i "todo"` | Case-insensitive |
| `rg -l "import React"` | List only file names |
| `rg "x" --json` | JSON output for processing with a script |
| `rg "x" -A 3 -B 2` | Show 3 lines after and 2 before the match |

Respects `.gitignore` by default.

---

## Git visual — lazygit

A full Git TUI. Run `lazygit` from the repository root.

Inside lazygit, the main keys:

| Key | What it does |
|---|---|
| `Tab` | Switch between panels (status, branches, commits, stash) |
| `Space` | Stage / unstage a file or hunk |
| `c` | Commit |
| `P` | Push |
| `p` | Pull |
| `b` | Branches |
| `s` | Stash |
| `?` | Contextual help |
| `q` | Quit |

Great for interactive rebase, conflict resolution, and partial staging.

---

## GitHub CLI — `gh`

Everything GitHub in the terminal.

| Command | What it does |
|---|---|
| `gh auth login` | Log in (run once for life) |
| `gh repo clone owner/repo` | Clone a repo |
| `gh repo view --web` | Open the current repo in the browser |
| `gh pr create` | Create a PR from the current branch |
| `gh pr list` | List PRs for the repo |
| `gh pr view 42` | Show details for PR #42 |
| `gh pr checkout 42` | Check out PR #42 locally |
| `gh issue list --assignee @me` | Your assigned issues |
| `gh run list` | Status of the latest Actions runs |
| `gh run watch` | Follow the most recent run in real time |

---

## Enhanced Git diff — delta

Already configured in your global `.gitconfig`. No need to run anything — just use it:

```powershell
git diff
git show HEAD
git log -p
```

Everything comes out with syntax highlighting, hunk navigation (`n` / `N` inside the pager), and line numbers side by side.

---

## Utilities in the profile

| Command | What it does |
|---|---|
| `which <cmd>` | Show the full path of an executable |
| `mkcd <folder>` | Create the folder and enter it |

---

## Where to view/edit the profile

```powershell
code $PROFILE             # opens in VS Code
notepad $PROFILE          # opens in Notepad
. $PROFILE                # reloads without reopening the terminal
```

The managed block is between:
```
# ===== BEGIN dev-setup =====
...
# ===== END dev-setup =====
```

Everything outside this block is yours (Oh My Posh + Terminal-Icons today).
