# dotfiles

Personal configuration for my development environment, managed with
[GNU Stow](https://www.gnu.org/software/stow/). Each top-level folder is a Stow "package"
that mirrors the real path relative to `$HOME`.

## Structure

```
dotfiles/
  nvim/.config/nvim/...           Neovim config (lazy.nvim + Lua)
  tmux/.config/tmux/tmux.conf     tmux config
  zsh/.zshrc                      zsh / Oh My Zsh config (secrets excluded)
  ghostty/.config/ghostty/...     Ghostty terminal config
  git/.gitconfig                  Global git config
  opencode/.config/opencode/...   opencode config
  openlogi/.config/openlogi/config.toml   OpenLogi mouse config (MX Master 4)
  bin/.local/bin/...              Personal scripts on $PATH (simshot)
```

## Install

### New machine (automated)

```sh
git clone git@github.com:Alex1478/dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh
```

`install.sh` is idempotent (safe to re-run) and:
1. Installs Homebrew if missing
2. Installs core tools (`stow`, `git`, `neovim`, `tmux`, `lazygit`, `starship`, `zoxide`, `ripgrep`, `fd`, `jq`) and the OpenLogi app (cask)
3. Backs up any pre-existing real config files/dirs that would conflict (to `~/.dotfiles-backup-<timestamp>/`)
4. Runs `stow` for all packages
5. Creates an empty, untracked `~/.zshrc.secrets` template if one doesn't exist yet
6. Clones tmux's plugin manager (TPM) if missing

After running it: `exec zsh`, fill in `~/.zshrc.secrets` with your real tokens, open `nvim`
(auto-installs plugins on first launch), then open `tmux` and press `prefix + I` to install
tmux plugins.

### Manual

```sh
brew install stow
cd ~/dotfiles
mkdir -p ~/.config/openlogi ~/.local/bin   # so stow links files inside them rather than the whole dirs
stow nvim tmux zsh ghostty git opencode openlogi bin
```

This creates symlinks such as `~/.config/nvim -> ~/dotfiles/nvim/.config/nvim`,
`~/.zshrc -> ~/dotfiles/zsh/.zshrc`, etc. To remove a package's symlinks: `stow -D <package>`.
To re-link after adding new files to a package: `stow <package>` again.

## Secrets

`zsh/.zshrc` does **not** contain any API keys/tokens. Instead it sources an untracked file,
`~/.zshrc.secrets`, if present:

```sh
[ -f "$HOME/.zshrc.secrets" ] && source "$HOME/.zshrc.secrets"
```

On a new machine, create `~/.zshrc.secrets` (outside this repo, never committed) with your own
export lines, e.g.:

```sh
export FIGHTCAMP_GITHUB_TOKEN=...
export OPENAI_API_KEY=...
export GEMINI_API_KEY=...
export SEGMENT_TOKEN=...
export ANTHROPIC_API_KEY=...   # used by Neovim's <leader>gg / <leader>gi grammar fixes
```

## Tools

### Neovim (`nvim/`)

Full plugin list, keymaps, and LSP setup are documented in
[`nvim/.config/nvim/README.md`](nvim/.config/nvim/README.md) — it covers lazy.nvim plugins
(telescope, harpoon, neo-tree, which-key, DAP, swift.nvim, git tooling, vim-tmux-navigator,
etc.) and every keymap in detail.

Note: selecting text in visual mode and pressing `<leader>gg` (fix grammar) or `<leader>gi`
(fix grammar + improve phrasing) rewrites the selection using a cheap Anthropic model via
`nvim/.config/nvim/scripts/fix-grammar.sh`. It needs `ANTHROPIC_API_KEY` in `~/.zshrc.secrets`
and `jq` installed.

### tmux (`tmux/`)

Config lives at `tmux/.config/tmux/tmux.conf` (tmux's native XDG config path — no `~/.tmux.conf`
needed). Highlights:

| Keymap | Action |
|---|---|
| `prefix` | `C-s` |
| `prefix + h/j/k/l` | Move focus between panes |
| `prefix + H` / `prefix + L` | Swap the current pane with the previous / next one (repeatable; replaces the default `prefix + L` "last session") |
| `prefix + <` / `prefix + >` | Move the current window left / right (repeatable; replaces the default window/pane menus) |
| `S-Left` / `S-Right` | Previous / next window (no prefix; shadows Shift+arrow in programs running inside tmux) |
| `C-S-Left` / `C-S-Right` | Move the current window left / right and follow it (no prefix) |
| `M-1` … `M-5` | Jump to window 1–5 (no prefix) |
| `prefix + \|` / `prefix + _` | Split vertical / horizontal |
| `prefix + g` | Open [lazygit](https://github.com/jesseduffield/lazygit) in a floating popup (90%×90%, auto-closes on exit; `<ctrl+c>` quits lazygit) |
| `prefix + r` | Reload tmux config |
| `prefix + S` / `prefix + R` | Save / restore session (tmux-resurrect) |

Windows are numbered from 1 (`base-index 1`) and renumbered when one closes, so `M-1`…`M-5`
match the window list.

Plugins (via TPM): `catppuccin/tmux`, `tmux-cpu`, `tmux-battery`, `tmux-resurrect`,
`tmux-continuum` (auto session restore), `vim-tmux-navigator` (paired with the Neovim plugin of
the same name for seamless `<C-h/j/k/l>` navigation between Neovim splits and tmux panes).

### zsh (`zsh/`)

Oh My Zsh + Powerlevel10k, `starship` and `zoxide` init, vim-mode keybindings
(`bindkey -v`) with a block/beam cursor indicator for normal/insert mode. Notable aliases:

| Alias | Action |
|---|---|
| `nv` | `nvim` |
| `cdroot` | `cd` to the current git repo's top-level directory |
| `ls` / `ll` / `l` | [`eza`](https://github.com/eza-community/eza) / `eza -la` / `eza -l` |
| `y` | Open [`yazi`](https://github.com/sxyazi/yazi); on quit, `cd` into the directory you were browsing |

`eza` and `yazi` aren't installed by `install.sh`: `brew install eza yazi`. `.zshrc` also puts
`~/.opencode/bin` and `~/.local/bin` on `$PATH`.

### Ghostty (`ghostty/`)

Terminal config: Catppuccin Mocha theme, JetBrainsMono Nerd Font, clipboard read/write allowed,
copy-on-select enabled.

### git (`git/`)

Global `.gitconfig`: Neovim (`nvimdiff`) as diff/merge tool (`git difftool` / `git mergetool`;
merge layout is `LOCAL,BASE,REMOTE` on top with `MERGED` below), `zdiff3` conflict markers,
Git LFS filters enabled.

### opencode (`opencode/`)

`opencode.jsonc`: default model `anthropic/opus-4-6`, asks before edits, allows bash freely, and
defines a `code-reviewer` subagent focused on security/readability/performance/maintainability.
It also loads the `@openchamber/opencode-claude` plugin, points the `claude-code` provider at
`~/.local/bin/claude`, and registers Xcode's MCP server (`xcrun mcpbridge`) as `xcode`.

`tui.json` adds Vim keybindings to the prompt (`@leohenon/opencode-vim-plugin`). `cli.json`
holds the v2 CLI settings: theme, scrolling, word-wrapped diffs, hidden thinking.
`service.json` stores opencode's local server password, so it's gitignored.

### OpenLogi (`openlogi/`)

Mouse config for [OpenLogi](https://openlogi.org/), a local-first Logitech Options+
alternative (`brew install --cask openlogi`, done by `install.sh`). Only
`~/.config/openlogi/config.toml` is stowed; the rest of that dir is runtime state (sockets,
locks, rotating `config.toml.backup.N`). OpenLogi rewrites the file when you change a setting
in the app, so changes show up as `git diff`s here.

MX Master 4 setup: DPI 600, SmartShift ratchet, thumbwheel scrolls horizontally.

| Button | Action |
|---|---|
| Back / Forward | `Cmd+[` / `Cmd+]` (in Zoom: `Cmd+Shift+A` / `Cmd+Shift+V`) |
| Gesture button up / down | Mission Control / Show Desktop |
| Gesture button left / right | Previous / next tab |
| Gesture button click | Reload page |
| DPI toggle | `Cmd+Alt+Shift+N` |

Device settings are keyed by the mouse's serial (`[devices."serial:..."]`), so they follow this
mouse to another Mac. A different MX Master 4 gets a new serial; copy the bindings under its key.

### bin (`bin/`)

Personal scripts, stowed into `~/.local/bin` (already on `$PATH` via `.zshrc`).

`simshot` saves a PNG screenshot of a booted iOS Simulator to `./Screenshots/` (created in the
current directory), named `<Device> - <YYYY-MM-DD at HH.MM.SS>.png`, and prints the path. It
uses `xcrun simctl`, so it works with Xcode's Device Hub, which has no screenshot shortcut.
Requires `jq`.

| Flag | Action |
|---|---|
| `-d <name\|udid>` | Pick the device (name is case-insensitive) |
| `-m alpha\|black\|ignored` | Corner mask (default `alpha`: transparent rounded corners) |
| `-c` | Also copy the image to the clipboard |
| `-o` | Reveal the file in Finder |
| `-h` | Help |

With several simulators booted and no `-d`, it picks the device named in the front Device Hub /
Simulator.app window. That needs Accessibility permission for your terminal (System Settings →
Privacy & Security → Accessibility). If the title can't be read, it uses the most recently used
booted simulator.
