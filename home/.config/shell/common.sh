# Shared by zsh and bash (macOS and Windows Git Bash).
# Sourced from ~/.zshrc and ~/.bashrc. Keep it POSIX-friendly.

# Native installs (Claude Code lives in ~/.local/bin/claude)
export PATH="$HOME/.local/bin:$PATH"

# Default editor (git commit, crontab -e, Ctrl+G in Claude Code)
export EDITOR="nvim"
export VISUAL="nvim"

# Rust: adds ~/.cargo/bin to PATH, only when rustup is installed.
# To start with Rust: brew install rustup && rustup-init
[ -f "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"

# Aliases
alias ..="cd .."
alias add="git add ."
alias push="git push"
alias pull="git pull"
alias m="git switch main"
# Plain claude: ~/.claude/settings.json sets "defaultMode": "auto" (an automated
# check reviews each action) and turns the sandbox on. --dangerously-skip-permissions
# would override both the auto-mode check and the prompts, so it is left off.
alias cc="claude"
alias co="codex --full-auto"
