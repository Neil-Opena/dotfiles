# ~/.bashrc - also used on Windows (Git Bash)

[ -f "$HOME/.config/shell/common.sh" ] && . "$HOME/.config/shell/common.sh"

command -v starship >/dev/null 2>&1 && eval "$(starship init bash)"
