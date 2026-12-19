#!/usr/bin/env bash
# Sets up this Mac from the dotfiles repo. Safe to re-run any time.
#
#   ./bootstrap.sh            apply everything
#   ./bootstrap.sh --dry-run  show what would change, change nothing
#
# Steps: Homebrew -> Brewfile -> ~/.dotfiles link -> config symlinks ->
# global AGENTS.md for every agent -> macOS settings (macos.sh) ->
# tpm, nvm/node, bun, Claude Code -> warn about brew packages not in Brewfile.
# A real file sitting where a symlink should go is moved to <file>.bak first.

set -euo pipefail

DRY_RUN=0
[[ "${1:-}" == "--dry-run" ]] && DRY_RUN=1

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES="$HOME/.dotfiles"

say()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
run()  { if ((DRY_RUN)); then echo "    would run: $*"; else "$@"; fi; }

# link <path in repo, relative to home/> <target in $HOME>
link() {
  local src="$DOTFILES/home/$1" dst="$2"
  if [[ ! -e "$REPO/home/$1" ]]; then
    echo "    skip $dst (no $1 in repo)"
    return
  fi
  if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then
    return
  fi
  if [[ -e "$dst" && ! -L "$dst" ]]; then
    echo "    backup $dst -> $dst.bak"
    ((DRY_RUN)) || mv "$dst" "$dst.bak"
  fi
  echo "    link $dst -> $src"
  ((DRY_RUN)) && return
  mkdir -p "$(dirname "$dst")"
  ln -sfn "$src" "$dst"
}

# --- Homebrew -----------------------------------------------------------------
say "Homebrew"
if ! command -v brew >/dev/null 2>&1 && [[ ! -x /opt/homebrew/bin/brew ]]; then
  run /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
[[ -x /opt/homebrew/bin/brew ]] && eval "$(/opt/homebrew/bin/brew shellenv)"

say "Brewfile packages (installs missing, does not upgrade)"
if ((DRY_RUN)); then
  brew bundle check --file="$REPO/Brewfile" --no-upgrade --verbose || true
else
  brew bundle --file="$REPO/Brewfile" --no-upgrade
fi

# --- Stable path to this repo -------------------------------------------------
say "~/.dotfiles -> $REPO"
if [[ "$(readlink "$DOTFILES" 2>/dev/null)" != "$REPO" ]]; then
  if [[ -e "$DOTFILES" && ! -L "$DOTFILES" ]]; then
    echo "~/.dotfiles exists and is not a symlink. Move it away and re-run." >&2
    exit 1
  fi
  run ln -sfn "$REPO" "$DOTFILES"
fi

# --- Config symlinks ----------------------------------------------------------
say "Config symlinks"
link .zshrc                         "$HOME/.zshrc"
link .bashrc                        "$HOME/.bashrc"
link .config/shell/common.sh        "$HOME/.config/shell/common.sh"
link .config/nvim_simple            "$HOME/.config/nvim"
link .config/tmux/tmux.conf         "$HOME/.config/tmux/tmux.conf"
link .config/wezterm/wezterm.lua    "$HOME/.config/wezterm/wezterm.lua"
link .config/herdr/config.toml      "$HOME/.config/herdr/config.toml"
link .config/starship.toml          "$HOME/.config/starship.toml"

# Claude Code: individual files only. ~/.claude also holds runtime state.
link .claude/settings.json          "$HOME/.claude/settings.json"
link .claude/settings.local.json    "$HOME/.claude/settings.local.json"
link .claude/statusline-command.sh  "$HOME/.claude/statusline-command.sh"
link .claude/hooks                  "$HOME/.claude/hooks"

# --- One global AGENTS.md for every agent -------------------------------------
say "Global agent instructions"
link AGENTS.md                      "$HOME/AGENTS.md"
link AGENTS.md                      "$HOME/.claude/CLAUDE.md"
link AGENTS.md                      "$HOME/.codex/AGENTS.md"
link AGENTS.md                      "$HOME/.config/opencode/AGENTS.md"

# --- macOS settings -----------------------------------------------------------
say "macOS settings"
if ((DRY_RUN)); then "$REPO/macos.sh" --dry-run; else "$REPO/macos.sh"; fi

# --- Things Homebrew doesn't cover --------------------------------------------
say "Tmux plugin manager"
[[ -d "$HOME/.tmux/plugins/tpm" ]] || run git clone https://github.com/tmux-plugins/tpm "$HOME/.tmux/plugins/tpm"

say "nvm + Node LTS"
if [[ ! -s "$HOME/.nvm/nvm.sh" ]]; then
  run bash -c "curl -fsSL https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.3/install.sh | PROFILE=/dev/null bash"
fi
if ((!DRY_RUN)); then
  export NVM_DIR="$HOME/.nvm"
  # shellcheck disable=SC1091
  set +u; source "$NVM_DIR/nvm.sh"; set -u
  nvm ls --no-colors default >/dev/null 2>&1 || nvm install --lts
fi

say "Bun"
[[ -x "$HOME/.bun/bin/bun" ]] || run bash -c "curl -fsSL https://bun.sh/install | bash"

say "Claude Code"
command -v claude >/dev/null 2>&1 || run npm install -g @anthropic-ai/claude-code

# --- Drift check: report only, never removes ----------------------------------
unlisted="$(brew bundle cleanup --file="$REPO/Brewfile" 2>/dev/null | awk '
  /^Would uninstall casks:/    { kind="cask";    next }
  /^Would uninstall formulae:/ { kind="formula"; next }
  /^Would/                     { kind="";        next }
  kind != ""                   { printf "    %-8s %s\n", kind ":", $0 }')"
if [[ -n "$unlisted" ]]; then
  say "Not in Brewfile (add them, or brew uninstall if unwanted)"
  echo "$unlisted"
fi

say "Done. Open a new terminal. In tmux, press prefix + I once to install plugins."
