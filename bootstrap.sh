#!/usr/bin/env bash
# Sets up this Mac from the dotfiles repo. Safe to re-run any time.
#
#   ./bootstrap.sh            apply everything
#   ./bootstrap.sh --dry-run  show what would change, change nothing
#
# First run asks a few machine-specific questions (git identity, mobile tools)
# and saves the answers locally, so later runs are quiet. With no terminal
# attached (agents, scripts) it never prompts; pass answers as env vars:
#   GIT_NAME, GIT_EMAIL, GIT_EMAIL_PERSONAL, GIT_PERSONAL_SSH_KEY,
#   GIT_PERSONAL_DIRS (space-separated), DOTFILES_MOBILE=1|0
#
# Steps: Homebrew -> questions -> Brewfile -> ~/.dotfiles link -> config symlinks ->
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

# --- Machine-specific questions (asked once, answers stay on this machine) ---
LOCAL_ENV="$HOME/.config/dotfiles/local.env"
INTERACTIVE=0
[[ -t 0 && -t 1 ]] && ((!DRY_RUN)) && INTERACTIVE=1

mobile_from_env="${DOTFILES_MOBILE:-}"
# shellcheck disable=SC1090
[[ -f "$LOCAL_ENV" ]] && source "$LOCAL_ENV"
[[ -n "$mobile_from_env" ]] && DOTFILES_MOBILE="$mobile_from_env"

if ((INTERACTIVE)) && ! command -v gum >/dev/null 2>&1; then
  brew install gum >/dev/null 2>&1 || true   # nicer prompts; plain read if this fails
fi

ask() {  # ask <label> [default] -> prints answer
  if command -v gum >/dev/null 2>&1; then
    gum input --prompt "? $1: " --value "${2:-}" --width 90
  else
    local a; read -rp "? $1 [${2:-}]: " a; echo "${a:-${2:-}}"
  fi
}
confirm() {  # confirm <question> -> exit 0 on yes
  if command -v gum >/dev/null 2>&1; then
    gum confirm --default=false "$1"
  else
    local a; read -rp "$1 [y/N] " a; [[ "$a" == [yY]* ]]
  fi
}

say "Mobile dev tools"
if [[ -z "${DOTFILES_MOBILE:-}" ]]; then
  if ((INTERACTIVE)); then
    if confirm "Install mobile dev tools (cocoapods, fastlane, openjdk, watchman, xcodegen, asc)?"; then
      DOTFILES_MOBILE=1
    else
      DOTFILES_MOBILE=0
    fi
    mkdir -p "$(dirname "$LOCAL_ENV")"
    echo "DOTFILES_MOBILE=$DOTFILES_MOBILE" > "$LOCAL_ENV"
  else
    echo "    not chosen yet, skipping (run in a terminal, or set DOTFILES_MOBILE=1)"
    DOTFILES_MOBILE=0
  fi
fi
echo "    mobile tools: $([[ "$DOTFILES_MOBILE" == 1 ]] && echo yes || echo no)  (change: edit $LOCAL_ENV)"
# Homebrew only passes HOMEBREW_* env vars through to the Brewfile
export HOMEBREW_DOTFILES_MOBILE="$DOTFILES_MOBILE"

say "Git identity (~/.gitconfig.local)"
if [[ -f "$HOME/.gitconfig.local" ]]; then
  echo "    already set: $(git config -f "$HOME/.gitconfig.local" user.name) <$(git config -f "$HOME/.gitconfig.local" user.email)>"
else
  git_name="${GIT_NAME:-}"; git_email="${GIT_EMAIL:-}"
  git_personal="${GIT_EMAIL_PERSONAL:-}"; git_key="${GIT_PERSONAL_SSH_KEY:-}"
  git_dirs="${GIT_PERSONAL_DIRS:-~/Documents/Personal/}"
  if ((INTERACTIVE)) && [[ -z "$git_name" ]]; then
    git_name="$(ask "Git name")"
    git_email="$(ask "Default email (work)")"
    git_personal="$(ask "Personal email (blank = same everywhere)")"
    if [[ -n "$git_personal" ]]; then
      git_dirs="$(ask "Folders that use the personal email (space-separated)" "$git_dirs")"
      default_key=""; [[ -f "$HOME/.ssh/id_ed25519_personal" ]] && default_key="~/.ssh/id_ed25519_personal"
      git_key="$(ask "SSH key for personal repos (blank = default key)" "$default_key")"
    fi
  fi
  if [[ -n "$git_name" && -n "$git_email" ]]; then
    if ((DRY_RUN)); then
      echo "    would write ~/.gitconfig.local for $git_name <$git_email>"
    else
      {
        echo "# Written by dotfiles bootstrap.sh. Machine-specific: not in the repo."
        printf '[user]\n\tname = %s\n\temail = %s\n' "$git_name" "$git_email"
        if [[ -n "$git_personal" ]]; then
          for d in $git_dirs; do
            printf '[includeIf "gitdir:%s"]\n\tpath = ~/.gitconfig.personal\n' "${d%/}/"
          done
        fi
      } > "$HOME/.gitconfig.local"
      if [[ -n "$git_personal" ]]; then
        {
          echo "# Identity for personal folders. Written by dotfiles bootstrap.sh."
          printf '[user]\n\temail = %s\n' "$git_personal"
          if [[ -n "$git_key" ]]; then printf '[core]\n\tsshCommand = ssh -i %s\n' "$git_key"; fi
        } > "$HOME/.gitconfig.personal"
      fi
      echo "    wrote ~/.gitconfig.local$([[ -n "$git_personal" ]] && echo " and ~/.gitconfig.personal")"
    fi
  elif ((DRY_RUN)); then
    echo "    would ask for git name and emails"
  else
    echo "    skipped: no terminal to ask in. Set GIT_NAME and GIT_EMAIL, or re-run in a terminal." >&2
  fi
fi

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
link .gitconfig                     "$HOME/.gitconfig"
link .config/git/ignore             "$HOME/.config/git/ignore"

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

say "Claude Code (native install, updates itself)"
[[ -x "$HOME/.local/bin/claude" ]] || run bash -c "curl -fsSL https://claude.ai/install.sh | bash"
# Remove an old npm copy so it can't shadow the native one
if command -v npm >/dev/null 2>&1 && npm ls -g --depth=0 @anthropic-ai/claude-code >/dev/null 2>&1; then
  run npm uninstall -g @anthropic-ai/claude-code
fi

# --- Drift check: report only, never removes ----------------------------------
# Only top-level formulae (brew leaves) and casks, not their dependencies.
installed_top="$(brew leaves 2>/dev/null; brew list --cask 2>/dev/null)"
unlisted="$( (brew bundle cleanup --file="$REPO/Brewfile" 2>/dev/null || true) | awk '
  /^Would uninstall casks:/    { kind="cask";    next }
  /^Would uninstall formulae:/ { kind="formula"; next }
  /^Would/                     { kind="";        next }
  kind != ""                   { print kind, $0 }' |
  while read -r kind name; do
    grep -qx "$name" <<<"$installed_top" && printf '    %-8s %s\n' "$kind:" "$name"
  done || true)"
if [[ -n "$unlisted" ]]; then
  say "Not in Brewfile (add them, or brew uninstall if unwanted)"
  echo "$unlisted"
fi

say "Done. Open a new terminal. In tmux, press prefix + I once to install plugins."
