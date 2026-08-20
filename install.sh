#!/usr/bin/env bash
# Installs this Neovim configuration on an Arch-family system (Arch, CachyOS, EndeavourOS).
#
# Usage:
#   ./install.sh                 # full install, including the Jupyter/notebook stack
#   ./install.sh --no-jupyter    # skip Python notebook tooling
#   ./install.sh --no-sudo       # skip pacman step (deps already installed)
#   ./install.sh --dry-run       # show what would happen

set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

WITH_JUPYTER=1; RUN_PACMAN=1; DRY=0
for a in "$@"; do case "$a" in
  --no-jupyter) WITH_JUPYTER=0 ;;
  --no-sudo)    RUN_PACMAN=0 ;;
  --dry-run)    DRY=1 ;;
  -h|--help)    sed -n '2,10p' "$0"; exit 0 ;;
  *) echo "unknown option: $a" >&2; exit 2 ;;
esac; done

say()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m warn:\033[0m %s\n' "$*"; }
die()  { printf '\033[1;31merror:\033[0m %s\n' "$*" >&2; exit 1; }
run()  { if [ "$DRY" = 1 ]; then echo "  [dry-run] $*"; else "$@"; fi; }

# ---------------------------------------------------------------- preflight
command -v pacman >/dev/null || die "pacman not found. This installer targets Arch-family systems."
[ "$(id -u)" -eq 0 ] && die "Do not run as root. It installs into your own \$HOME (sudo is used only for pacman)."

# ---------------------------------------------------------------- packages
PKGS=(neovim git base-devel nodejs npm ripgrep fd curl unzip wget imagemagick)
[ "$WITH_JUPYTER" = 1 ] && PKGS+=(python-jupyter-client python-ipykernel python-numpy
                                 python-pandas python-matplotlib python-scikit-learn)

if [ "$RUN_PACMAN" = 1 ]; then
  say "Installing system packages (${#PKGS[@]} packages, sudo required)"
  run sudo pacman -Sy --needed --noconfirm "${PKGS[@]}"
else
  say "Skipping pacman (--no-sudo)"
fi

# ---------------------------------------------------------------- backup
STAMP="$(date +%Y%m%d-%H%M%S)"
backup() {
  local p="$1"
  if [ -e "$p" ]; then
    say "Backing up existing $p -> $p.bak-$STAMP"
    run mv "$p" "$p.bak-$STAMP"
  fi
}
CONF="${XDG_CONFIG_HOME:-$HOME/.config}"
DATA="${XDG_DATA_HOME:-$HOME/.local/share}"
STATE="${XDG_STATE_HOME:-$HOME/.local/state}"

backup "$CONF/nvim"
backup "$CONF/lazyvim_offline"
# Stale plugin/state dirs from a previous config will break a fresh bootstrap.
backup "$DATA/nvim"
backup "$STATE/nvim"

say "Installing configs into $CONF"
run mkdir -p "$CONF"
run cp -r "$HERE/nvim" "$CONF/nvim"
run cp -r "$HERE/lazyvim_offline" "$CONF/lazyvim_offline"
[ -f "$HERE/vimrc" ] && [ ! -e "$HOME/.vimrc" ] && run cp "$HERE/vimrc" "$HOME/.vimrc"

[ "$DRY" = 1 ] && { say "Dry run complete."; exit 0; }

# ---------------------------------------------------------------- bootstrap
# Order matters. nvim-treesitter (main branch) shells out to the `tree-sitter`
# CLI to compile grammars. On a cold install that CLI does not exist yet, so the
# first parser pass fails with ENOENT. We therefore install plugins, then the
# CLI, and only then compile parsers.
nv() { nvim --headless "$@" +qa 2>&1 | tail -n 3 || true; }

say "1/4  Installing plugins from lazy-lock.json"
nv "+Lazy! install"

say "2/4  Installing tree-sitter CLI (must precede parser compilation)"
nvim --headless -c "MasonInstall tree-sitter-cli" \
     -c "lua vim.defer_fn(function() vim.cmd('qa!') end, 120000)" 2>&1 | tail -n 2 || true

say "3/4  Compiling treesitter parsers"
nvim --headless -c "lua vim.defer_fn(function() vim.cmd('qa!') end, 240000)" 2>&1 | tail -n 2 || true

say "4/4  Installing language servers"
nvim --headless -c "MasonInstall lua-language-server pyright ruff stylua shfmt" \
     -c "lua vim.defer_fn(function() vim.cmd('qa!') end, 240000)" 2>&1 | tail -n 2 || true

# ---------------------------------------------------------------- verify
say "Verifying"
FAIL=0
check() { printf '  %-34s' "$1"; if eval "$2" >/dev/null 2>&1; then echo "OK"; else echo "FAILED"; FAIL=1; fi; }
check "nvim launches cleanly"      "nvim --headless -c 'qa!'"
check "plugins installed"          "[ \"\$(ls '$DATA/nvim/lazy' 2>/dev/null | wc -l)\" -ge 30 ]"
check "ipynb.nvim present"         "[ -d '$DATA/nvim/lazy/ipynb.nvim' ]"
# Ask Neovim itself rather than guessing a path: nvim-treesitter's install
# location has moved between versions (currently $XDG_DATA_HOME/nvim/site/parser).
check "treesitter parsers built"   "[ \"\$(ls '$DATA/nvim/site/parser'/*.so 2>/dev/null | wc -l)\" -ge 10 ]"
check "ipynb parser usable"        "nvim --headless -c \"lua os.exit(select(1, pcall(vim.treesitter.language.inspect, 'ipynb')) and 0 or 1)\" 2>/dev/null"
check "pyright installed"          "[ -e '$DATA/nvim/mason/bin/pyright-langserver' ]"
check "ruff installed"             "[ -e '$DATA/nvim/mason/bin/ruff' ]"
if [ "$WITH_JUPYTER" = 1 ]; then
  check "jupyter_client importable" "python3 -c 'import jupyter_client'"
  check "a jupyter kernel exists"   "python3 -m jupyter_client.kernelspecapp list | grep -q python3"
fi

echo
if [ "$FAIL" = 0 ]; then
  say "Install complete. Launch with:  nvim"
  echo "     Offline/no-toolchain fallback:  NVIM_APPNAME=lazyvim_offline nvim"
else
  warn "Some checks failed. See README.md -> Troubleshooting."
  exit 1
fi
