# Vis (Void Linux) — Tokyo Night Config

A modular, lightweight configuration for [vis](https://github.com/martanne/vis) (modal editor) tuned for Void Linux.

## What this provides

- **Tokyo Night (Storm-inspired)** theme (`themes/tokyo-night.lua`)
- **Sensible coding defaults**: line numbers, autoindent, 4-space tabs (expandtab), cursorline, search defaults
- **Git integration** (via `git` CLI): `:GitStatus`, `:GitDiff`, `:GitLog`, `:GitBranch`
- **Fuzzy file finder** (via `fzf` + `rg`): `:Files`
- **System clipboard** integration (Wayland/X11/vis-clipboard): `:ClipboardCopy`, `:ClipboardPaste`
- **LSP integration (optional/guarded)**: detects `vis-lspc` + language servers; provides `:LspInfo` (does not claim LSP works unless a compatible client is installed)
- **Custom status line**: filename, modified, filetype, mode, line/col/%

## Directory structure

```text
~/.config/vis/
├── visrc.lua
├── themes/
│   └── tokyo-night.lua
├── plugins/
│   ├── git.lua
│   ├── fuzzy.lua
│   ├── clipboard.lua
│   ├── statusline.lua
│   └── lsp.lua
└── README.md
```

## Requirements (Void Linux)

### Already common / used by this config
- `vis` (Lua + curses)
- `lua53-lpeg` (syntax highlighting / lexers; vis on Void uses Lua 5.3)
- `git`
- `fzf`
- `ripgrep` (`rg`) — preferred for `:Files` (respects `.gitignore`)
- `wl-clipboard` (Wayland) or `xclip`/`xsel` (X11) — `vis-clipboard` is also used when available

### Install (XBPS)

Check packages first:
```sh
xbps-query -Rs vis fzf ripgrep git lua53-lpeg wl-clipboard tmux
```

Install (requires sudo; system package install):
```sh
sudo xbps-install -S vis git fzf ripgrep lua53-lpeg wl-clipboard tmux
```

### Language servers (optional, for LSP)

Verified Void packages (names may vary by repo state; verify first):
```sh
xbps-query -Rs python3-lsp-server rust-analyzer gopls clang-tools-extra
sudo xbps-install -S clang-tools-extra python3-lsp-server
# optional:
sudo xbps-install -S rust-analyzer gopls
```

Not found in Void repos on this system (manual options):
- **lua-language-server**: not available as `lua-language-server` via XBPS here. Install a prebuilt release to `~/.local/bin` (or build from source) and ensure it's on `PATH`.
- **typescript-language-server**: install via npm (node/npm required):
  ```sh
  npm i -g --prefix ~/.local typescript typescript-language-server
  # ensure ~/.local/bin is on PATH
  ```

## LSP client (vis-lspc)

This config includes a **defensive** LSP module (`plugins/lsp.lua`). It only activates if a compatible `vis-lspc` Lua module/installation is found.

- Project: https://gitlab.com/muhq/vis-lspc
- Status on this system: **not installed** and not packaged in Void XBPS.
- Compatibility note: `vis-lspc` targets vis' Lua API; verify compatibility with your installed `vis` version (`vis 0.9 +curses +lua +acl` on this machine) before relying on it.

Manual install (example; review upstream README first):
```sh
git clone https://gitlab.com/muhq/vis-lspc.git ~/.config/vis/vis-lspc
# then follow upstream install instructions; this config also probes ~/.config/vis/vis-lspc/vis-lspc.lua
```

Use `:LspInfo` to see whether the client and servers are detected.

## Commands

| Command | Description |
|---|---|
| `:Files` | Fuzzy-find project files (fzf). Uses `rg --files` when available, respects `.gitignore`. |
| `:GitStatus` | Show `git status --short --branch` in a scratch buffer |
| `:GitDiff` | Show `git diff` (or staged diff if no unstaged changes) |
| `:GitLog` | Show recent git log graph |
| `:GitBranch` | Show current branch / branch list |
| `:ClipboardCopy` | Copy selection (or current line) to system clipboard |
| `:ClipboardPaste` | Paste system clipboard at cursor/selection |
| `:LspInfo` | Show LSP client/server detection status |

## Keybindings (Normal mode)

Leader is **Space** (space-prefix mappings; this means bare Space is a prefix in normal mode).

| Key | Action |
|---|---|
| `Space f` | Fuzzy file finder (`:Files`) |
| `Space g` | Git status |
| `Space d` | Git diff |
| `Space l` | Git log |
| `Space w` | Save (`:w`) |
| `Space q` | Quit (`:q`) |
| `Space y` | Copy to system clipboard |
| `Space p` | Paste from system clipboard |
| `Space i` | LSP info |

Visual mode:
| Key | Action |
|---|---|
| `Space y` | Copy selection to system clipboard |

## Clipboard troubleshooting

- **Wayland**: needs `wl-copy`/`wl-paste` and `WAYLAND_DISPLAY` set. This config auto-detects.
- **X11**: needs `xclip` or `xsel` and `DISPLAY` set.
- **vis-clipboard**: used as a fallback when available; it auto-detects backend.
- **SSH/headless**: no system clipboard may be available; commands will show a clear error instead of crashing.
- Test manually:
  ```sh
  printf 'hello' | wl-copy && wl-paste --no-newline
  vis-clipboard --usable && echo ok
  ```

## Theme customization

Edit `themes/tokyo-night.lua`. Colors are defined in the `colors` table and applied via `lexers.STYLE_*` fields (Vis theme API).

To switch back to the built-in theme, change in `visrc.lua`:
```lua
setopt('set theme default-256')
```

## Adding another language server

Edit `plugins/lsp.lua` and add an entry to the `servers` list in `report_status()` (and, when using a real `vis-lspc` integration, to that client's server configuration per upstream docs). This config intentionally does not guess `vis-lspc` APIs.

## Disabling a module

In `visrc.lua`, comment out the corresponding `safe_require`/`setup` lines. For example, to disable LSP:

```lua
-- local lsp = safe_require('plugins.lsp')
-- if lsp and lsp.setup then lsp.setup() end
```

## Notes / compatibility

- Targeted for **Vis 0.9** (`+lua +curses`) on **Void Linux**.
- Uses Vis Lua API (`vis.events.subscribe`, `vis:map`, `vis:command_register`, `vis:pipe/io.popen`) — no Vim/Neovim API.
- `visrc.lua` backs up old config as `visrc.lua.bak.<timestamp>` when replaced by this setup.
