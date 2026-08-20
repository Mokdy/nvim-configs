# Neovim configuration

A LazyVim-based Neovim setup with native Jupyter notebook editing.

Targets **Arch-family Linux** (Arch, CachyOS, EndeavourOS). Verified end-to-end in a
clean CachyOS container with no Neovim preinstalled.

## Install

```sh
git clone <this-repo> nvim-config-pack
cd nvim-config-pack
./install.sh
```

The installer backs up anything already at `~/.config/nvim`, `~/.config/lazyvim_offline`,
`~/.local/share/nvim`, and `~/.local/state/nvim` to `<path>.bak-<timestamp>` before writing.
Nothing is deleted.

Options:

| Flag | Effect |
|---|---|
| `--no-jupyter` | Skip the Python notebook stack (~200 MB) |
| `--no-sudo` | Skip `pacman`; assumes dependencies are present |
| `--dry-run` | Print actions without making changes |

Expect 5-10 minutes on first run: it compiles ~29 treesitter parsers and downloads
language servers.

## What you get

- **LazyVim** with Copilot (`ai.copilot-native`), sidekick, and Python (`lang.python`) extras
- **ipynb.nvim** — edits `.ipynb` files natively, so cell outputs survive a save. No
  jupytext round-trip.
- **pyright + ruff** for Python, including inside notebook cells
- Custom sidebar and VSCode-style tabs (`lua/util/`)

Two configs ship here:

- `nvim/` — the main config (default)
- `lazyvim_offline/` — same base with mason and treesitter auto-install disabled, for
  machines with no network or no compiler. Launch with
  `NVIM_APPNAME=lazyvim_offline nvim`.

## Notebooks

Open any `.ipynb` directly. `<leader>ks` starts a kernel; `<C-CR>` executes a cell
(`<leader>kx` if your terminal does not distinguish Ctrl+Enter). `<leader>k` shows the
full menu.

Inline images require a terminal implementing the **kitty graphics protocol** — kitty or
Ghostty. Everything else works in any terminal; you just will not see plots. Inside tmux,
add `set -g allow-passthrough on`.

Notebooks saved in the older **nbformat 4.0** are upgraded to **4.5** on first save, which
adds an `id` to every cell. No content is lost, but expect a one-time large diff on those
files.

## Not included

- **Copilot credentials.** Auth lives in `~/.config/github-copilot/`, deliberately not
  packaged. Run `:LspCopilotSignIn` after install, or ignore it if you do not use Copilot.
- Machine-local state, undo history, and shada.

## Troubleshooting

**`tree-sitter` ENOENT / parsers fail to compile.** The treesitter CLI must exist before
grammars are built; `install.sh` sequences this, but if you bootstrap by hand run
`:MasonInstall tree-sitter-cli`, restart, then `:TSUpdate`.

**Notebook opens as raw JSON.** ipynb.nvim did not load. It is intentionally *not*
lazy-loaded: Neovim maps `.ipynb` to filetype `json`, so an `ft = "ipynb"` trigger never
fires. Check `lua/plugins/ipynb.lua` still has no `ft` key.

**`Import "numpy" could not be resolved`** while cells run fine — pyright and the kernel
disagree on interpreter. Confirm with `import sys; print(sys.executable)` in a cell and
point pyright at the same Python.

**Kernel will not start.** `python3 -c "import jupyter_client"` must succeed. Note that
ipynb.nvim prefers a `.venv`/`venv` found by walking up from the notebook's directory
before falling back to system Python.

**`Cannot find any fd binary`** — install `fd` (`sudo pacman -S fd`); venv-selector hard
-fails without it.

**Health checks:** `:checkhealth ipynb`, `:checkhealth snacks`, `:checkhealth lazy`.
