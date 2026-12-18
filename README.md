# jmoul-nvim

My Neovim setup. One `init.lua`, the same file on Windows and Linux. Clone it into Neovim's config
folder, start Neovim, and it installs everything else itself.

## Set up a new machine

**You need:** Neovim 0.12 or newer, git, and Python 3 (the Python tooling installs through pip).
Nice to have: [ripgrep](https://github.com/BurntSushi/ripgrep) for project-wide text search, and a
[Nerd Font](https://www.nerdfonts.com/) in your terminal for the icons.

Windows (PowerShell):

```powershell
git clone https://github.com/jpmoulton/jmoul-nvim "$env:LOCALAPPDATA\nvim"
```

Linux / macOS:

```sh
git clone https://github.com/jpmoulton/jmoul-nvim ~/.config/nvim
```

Then run `nvim`. The first start downloads the plugins (a few seconds) and then the Python language
servers in the background (a minute or two; `:Mason` shows progress).

Linux notes:

- Distro packages of Neovim are often too old. Use the release tarball or AppImage from
  [neovim/neovim releases](https://github.com/neovim/neovim/releases).
- Debian/Ubuntu need `python3-venv` for the Python tooling, and `xclip` or `wl-clipboard` for
  copy/paste with the system clipboard.

## Keys

Space is the leader key. Press Space and wait: a panel lists what you can press next.

| Keys | What it does |
|---|---|
| `Space w` / `Space q` | save / close window |
| `Space ff` | find a file by name |
| `Space fg` | search text across the project |
| `Space fb` | switch between open files |
| `Space fh` | search Neovim's help |
| `Space e` | file explorer (`h`/`l` to go up/in, `q` to close) |
| `Space tt` / `Space tv` | terminal below / on the right |
| `Space c` | Claude Code in a window on the right (also `:Claude`) |
| `Space k` | toggle the koi pond |
| `Space d` | show the full error under the cursor |
| `Ctrl h/j/k/l` | move to the window left/down/up/right |
| `Alt h/j/k/l` | same, but works from inside a terminal too |
| `Esc` | clear search highlighting |

In code (once the language server has started):

| Keys | What it does |
|---|---|
| type `.` or start a name | completion menu; `Tab` / `Shift Tab` to move, `Enter` to accept |
| `K` | documentation for the thing under the cursor |
| `Ctrl s` (while typing) | show a function's arguments |
| `gd` | go to definition (`Ctrl o` jumps back) |
| `Space lr` | rename everywhere |
| `Space la` | quick fixes |
| `Space lu` | where is this used? |
| `Space lf` | format the file |

In a terminal window you are typing into the shell, not Neovim. `Alt h/j/k/l` moves to another
window. `Ctrl \` then `Ctrl n` stays in the terminal window but lets you scroll and copy.

## What is installed

| Plugin | For |
|---|---|
| [catppuccin](https://github.com/catppuccin/nvim) | colour scheme (Mocha) |
| [mini.nvim](https://github.com/nvim-mini/mini.nvim) | file finder, file explorer, status line, icons |
| [which-key](https://github.com/folke/which-key.nvim) | the key-hint panel |
| [gitsigns](https://github.com/lewis6991/gitsigns.nvim) | git change marks beside line numbers |
| [nvim-lspconfig](https://github.com/neovim/nvim-lspconfig), [mason](https://github.com/mason-org/mason.nvim), [mason-lspconfig](https://github.com/mason-org/mason-lspconfig.nvim) | language servers and their installer |
| [jmoul-nvim-koi-pond](https://github.com/jpmoulton/jmoul-nvim-koi-pond) | the pond |

Language servers (installed by Mason): `basedpyright` (Python completion, types, navigation) and
`ruff` (Python linting and formatting). For Python to see a project's packages, activate its
virtual environment before starting `nvim`.

Completion, commenting (`gcc`), and the plugin manager are built into Neovim; no plugin needed.

## Changing things

- **Add a language:** open `:Mason`, find its server, add the name to `ensure_installed` in section 4
  of `init.lua`.
- **Add a plugin:** add its GitHub address to the `vim.pack.add` list in section 3, then restart.
- **Update plugins:** `:packupdate`, review, then `:write` to confirm. Commit the changed
  `nvim-pack-lock.json` so other machines get the same versions.
- **Remove a plugin:** delete its line, then `:packdel <name>`.
- **Turn off the pond at startup:** delete section 6.

After changing `init.lua`, restart Neovim (or `:restart`).
