# Neovim Config

Personal Neovim configuration using [lazy.nvim](https://github.com/folke/lazy.nvim) as the
plugin manager. Leader key is `<Space>`.

## Structure

```
init.lua                 -- entry point, requires everything below
lua/config/
  options.lua             -- vim.opt settings
  globals.lua             -- leader key, global flags
  lazy.lua                -- bootstraps lazy.nvim
  lsp.lua                 -- native vim.lsp.enable() setup + diagnostics config
  colorscheme.lua         -- active colorscheme
  keymap.lua              -- general (non-plugin) keymaps
  ai_grammar.lua          -- AI grammar/writing fixes for the visual selection
  autocmds.lua            -- general (non-plugin) autocmds (e.g. auto-reload on external changes)
lua/plugins/*.lua         -- one file per plugin (or plugin group), lazy.nvim spec
lsp/*.lua                 -- per-server LSP configs (lua_ls, clangd, sourcekit)
scripts/fix-grammar.sh    -- helper called by ai_grammar.lua (Anthropic API)
```

## Plugins

| Plugin | Purpose |
|---|---|
| [lazy.nvim](https://github.com/folke/lazy.nvim) | Plugin manager |
| [kanagawa.nvim](https://github.com/rebelot/kanagawa.nvim) | Active colorscheme |
| [catppuccin](https://github.com/catppuccin/nvim) | Alternate colorscheme (disabled) |
| [telescope.nvim](https://github.com/nvim-telescope/telescope.nvim) | Fuzzy finder (files, grep, buffers, help) |
| [neo-tree.nvim](https://github.com/nvim-neo-tree/neo-tree.nvim) | File explorer sidebar |
| [harpoon](https://github.com/ThePrimeagen/harpoon) (harpoon2 branch) | Pin and instantly jump between frequently used files |
| [which-key.nvim](https://github.com/folke/which-key.nvim) | On-demand popup showing available keymaps (manual trigger only, no auto-popup) |
| [blink.cmp](https://github.com/saghen/blink.cmp) | Completion engine |
| [nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter) | Syntax highlighting / indent via treesitter |
| [lualine.nvim](https://github.com/nvim-lualine/lualine.nvim) | Statusline |
| [render-markdown.nvim](https://github.com/MeanderingProgrammer/render-markdown.nvim) | Rendered markdown preview in-buffer |
| [git-conflict.nvim](https://github.com/akinsho/git-conflict.nvim) | Merge conflict highlighting/navigation |
| [diffview.nvim](https://github.com/sindrets/diffview.nvim) | Git diff / merge tool views |
| [gitsigns.nvim](https://github.com/lewis6991/gitsigns.nvim) | Git gutter signs, hunk preview, blame |
| [nvim-dap](https://github.com/mfussenegger/nvim-dap) + [nvim-dap-ui](https://github.com/rcarriga/nvim-dap-ui) + [mason-nvim-dap.nvim](https://github.com/jay-babu/mason-nvim-dap.nvim) | Debug Adapter Protocol client/UI (C/C++ via codelldb) |
| [mason.nvim](https://github.com/williamboman/mason.nvim) | LSP/DAP tool installer |
| [swift.nvim](https://github.com/devswiftzone/swift.nvim) | Swift tooling: build/run/test, linter, formatter, debugger, Xcode integration (loads only for `.swift` files) |
| [nvim-cmp](https://github.com/hrsh7th/nvim-cmp), [LuaSnip](https://github.com/L3MON4D3/LuaSnip) | Completion/snippets dependencies for swift.nvim |
| [alpha-nvim](https://github.com/goolord/alpha-nvim) | Start screen shown on launch with custom header and menu (config in `lua/config/alpha.lua`) |
| [noice.nvim](https://github.com/folke/noice.nvim) | UI for messages/cmdline/popupmenu (disabled) |
| [mini.icons](https://github.com/echasnovski/mini.icons) | Icon provider used by which-key |
| [vim-tmux-navigator](https://github.com/christoomey/vim-tmux-navigator) | Seamless `<C-h/j/k/l>` navigation between Neovim splits and tmux panes |

### LSP servers (native `vim.lsp.enable`)

- `lua_ls` — Lua
- `clangd` — C/C++ (with `--background-index`, `--clang-tidy`, compile-commands in `build/`)
- `sourcekit` — Swift (configured natively; swift.nvim's own LSP feature is disabled to avoid
  double setup, see `lua/plugins/swift.lua` and `lua/config/lsp.lua`)

## Keymaps

Leader is `<Space>`.

### General

| Keymap | Mode | Action |
|---|---|---|
| `j` / `k` / `<Down>` / `<Up>` | n, x, i | Move by visual line (`gj`/`gk`) instead of logical line |
| `<A-j>` / `<A-k>` | n | Move current line down / up |
| `<A-j>` / `<A-k>` | v | Move selected block down / up |
| `<leader>y` | n, x | Copy to system clipboard |
| `<leader>p` / `<leader>P` | n, x | Paste from system clipboard after / before cursor |
| `<leader>bb` | n | Switch to alternate buffer |
| `<leader>bn` / `<leader>bp` | n | Next / previous buffer |
| `<leader>/` | n | Toggle search highlighting (and redraw) |
| `<leader>lb` | n | Toggle wrapping at word boundaries (`linebreak`) |
| `\|` / `_` | n | Vertical / horizontal split |
| `<C-h>` `<C-j>` `<C-k>` `<C-l>` | n, t | Move focus left / down / up / right — seamlessly crosses into tmux panes too (vim-tmux-navigator) |
| `<Esc>` | n | Clear search highlight |
| `<C-Up>` `<C-Down>` `<C-Left>` `<C-Right>` | n | Resize current split |
| `jj` | i | Exit insert mode |
| `=` | n | Format current file (LSP) |
| `<leader>rn` | n | LSP rename |
| `<leader>ca` | n | LSP code action |
| `<leader>sh` | n | Switch header/source (clangd only) |

### DAP (debugger, `nvim-dap`)

| Keymap | Action |
|---|---|
| `<leader>dc` | Continue |
| `<leader>dn` | Step over |
| `<leader>di` | Step into |
| `<leader>do` | Step out |
| `<leader>db` | Toggle breakpoint |
| `<leader>dt` | Terminate |
| `<leader>du` | Toggle DAP UI |

### Telescope

| Keymap | Action |
|---|---|
| `<leader>ff` | Find files |
| `<leader>fg` | Live grep |
| `<leader>fb` | List buffers |
| `<leader>fh` | Help tags |

### Neo-tree

| Keymap | Action |
|---|---|
| `<leader>E` | Toggle Neo-tree sidebar |
| `<leader>e` | Focus Neo-tree on current file |

Inside Neo-tree window: `l` open, `Z` expand all nodes, `z` close all nodes.

Dotfiles/dot-directories are hidden by default (`hide_dotfiles = true`), except for a whitelist
of common config file/folder names (`.config`, `.gitconfig`, `.zshrc`, `.zshrc.secrets`,
`.tmux.conf`, `.gitignore`) which always render normally via `filtered_items.always_show` — this
keeps a dotfiles-style repo fully browsable without dimming, while dotfiles in unrelated
projects stay hidden as usual.

### Harpoon

| Keymap | Action |
|---|---|
| `<leader>a` | Add current file to harpoon list |
| `<leader>h` | Toggle harpoon quick-menu |
| `<leader>1` `<leader>2` `<leader>3` `<leader>4` | Jump to harpoon slot 1–4 |
| `<C-S-P>` / `<C-S-N>` | Jump to previous / next harpoon file |

Inside the quick-menu buffer: `<CR>` selects the file under cursor, `q`/`<Esc>` closes,
delete/reorder lines like a normal buffer to remove/reorder entries (auto-saved on leave).

### Alpha (start screen)

| Keymap | Action |
|---|---|
| `E` | New file |
| `F` | Find file (in `$HOME/Workspace` via Telescope) |
| `R` | Recent files (Telescope oldfiles) |
| `S` | Edit config (`$MYVIMRC`) |
| `Q` | Quit Neovim |

### Which-key

| Keymap | Action |
|---|---|
| `<leader>?` | Show buffer-local keymaps popup (manual only — no auto popup while typing) |

### Git

| Keymap | Action |
|---|---|
| `<leader>jo` | Open Diffview |
| `<leader>jc` | Close Diffview |
| `<leader>jp` | Gitsigns preview hunk |
| `<leader>jt` | Gitsigns toggle current line blame |

`git-conflict.nvim` adds these buffer-local mappings, but **only in buffers that actually
contain conflict markers** (they appear on `GitConflictDetected` and are removed again once the
conflict is resolved):

| Keymap | Mode | Action |
|---|---|---|
| `co` | n, v | Choose ours (current) |
| `ct` | n, v | Choose theirs (incoming) |
| `cb` | n, v | Choose both |
| `c0` | n, v | Choose none |
| `]x` | n | Next conflict |
| `[x` | n | Previous conflict |

Diagnostics are suppressed in conflicted buffers by our own autocmds in `plugins/git.lua`
rather than by the plugin's `disable_diagnostics` option. Upstream still calls
`vim.diagnostic.disable()`, which was **removed in Neovim 0.12**; that error aborts the
plugin's `GitConflictDetected` callback before it installs the mappings above, so the option
must stay `false` or all the conflict keymaps silently stop working.

### AI grammar (visual mode)

| Keymap | Action |
|---|---|
| `<leader>gg` | Fix grammar/spelling/punctuation in the selection (minimal edit) |
| `<leader>gi` | Fix grammar **and** improve clarity, concision, and flow |

Select text in visual mode and hit the keymap: the selection is piped to
`scripts/fix-grammar.sh`, which asks a cheap Anthropic model to correct it, and the result
replaces the selection as a single undoable change. The request runs asynchronously, so Neovim
stays usable while it's in flight (a notification is shown when it starts and when it lands).
`<leader>gg` is the conservative option — it only fixes mistakes and keeps your wording;
`<leader>gi` is allowed to rewrite for clarity while keeping your voice.

Requires `ANTHROPIC_API_KEY` in the environment (set it in the untracked `~/.zshrc.secrets`, see
the root README) plus `curl` and `jq`. The model defaults to `claude-haiku-4-5` and can be
overridden with the `GRAMMAR_MODEL` env var. Blockwise (`<C-v>`) selections are not supported;
charwise and linewise are. If the API call fails, the error is shown and the buffer is left
untouched.

### Swift (`.swift` files only, via swift.nvim)

> Note: swift.nvim sets these globally once a `.swift` buffer triggers the plugin to load, which
> means `<leader>sh` and the `<leader>d*` bindings below will shadow the general `<leader>sh`
> (switch header/source) and DAP `<leader>d*` keymaps for the rest of the session.

| Keymap | Action |
|---|---|
| `<F5>` | Debug: continue/run |
| `<F9>` | Debug: toggle breakpoint |
| `<F10>` / `<F11>` / `<F12>` | Debug: step over / into / out |
| `<leader>db` / `<leader>dB` | Toggle breakpoint / clear all breakpoints |
| `<leader>dc` / `<leader>ds` / `<leader>dr` | Continue / stop / run |
| `<leader>dv` / `<leader>dt` | Show variables / backtrace |
| `<leader>du` | Toggle debug UI |
| `<leader>bb` / `<leader>br` / `<leader>bt` / `<leader>bc` | Build / run / test / clean |
| `<leader>sf` (n), `<leader>sf` (v) | Format file / format selection |
| `<leader>sl` / `<leader>sL` | Lint / lint and fix |
| `<leader>st` / `<leader>sT` | Select target / list targets |
| `<leader>ss` | List snippets |
| `<leader>xb` / `<leader>xs` / `<leader>xo` | Xcode: build / select scheme / open in Xcode.app (macOS only) |
| `<leader>si` / `<leader>sv` | Plugin info / version info |
| `<leader>sh` | Health check |

### LSP (sourcekit / Swift buffers, on attach)

| Keymap | Action |
|---|---|
| `gd` | Go to definition |
| `K` | Hover |
| `gi` | Go to implementation |
| `gr` | Find references |
| `<leader>rn` | Rename |
| `<leader>ca` | Code action |

## Auto-reload on external changes

`autoread` (options.lua) plus autocmds in `lua/config/autocmds.lua` make Neovim automatically
reload a buffer when the file changes on disk (e.g. an AI coding agent like opencode edits it in
another pane). Triggers on `FocusGained`, `BufEnter`, and `CursorHold`/`CursorHoldI` (so it also
picks up changes while idling in the same buffer, not just when switching focus); `updatetime` is
lowered to `300` so the `CursorHold` check fires quickly. A notification is shown via
`FileChangedShellPost` when a reload happens. If the buffer has unsaved local changes, Neovim
falls back to its normal conflict prompt instead of silently overwriting them.

## Tmux integration

This config pairs with `~/.tmux.conf` (outside this repo) for a smoother workflow:

- **`vim-tmux-navigator`** (see Plugins above) lets `<C-h>` / `<C-j>` / `<C-k>` / `<C-l>` move
  focus seamlessly between Neovim splits and tmux panes — no need to think about which one
  you're in.
- **`prefix+g`** opens [lazygit](https://github.com/jesseduffield/lazygit) in a floating tmux
  popup (90% width/height) via `display-popup`. The popup closes automatically when you quit
  lazygit (`q`), so it acts as a quick toggle without needing a dedicated pane.
- Tmux pane navigation is also bound directly to `prefix+h/j/k/l` (`select-pane`), independent of
  the Neovim-aware navigator above.
