#!/usr/bin/env bash
# macOS system settings as code. Run by ./bootstrap.sh; safe to run alone.
#
#   ./macos.sh            apply settings that differ from what's below
#   ./macos.sh --dry-run  show what would change
#
# Only settings changed from macOS defaults are listed. Find a setting's key:
#   defaults read > before.txt; (change it in System Settings); defaults read > after.txt; diff before.txt after.txt

set -euo pipefail

DRY_RUN=0
[[ "${1:-}" == "--dry-run" ]] && DRY_RUN=1
CHANGED=()

# set_default <domain> <key> <-bool|-int|-string> <value>
set_default() {
  local domain="$1" key="$2" type="$3" value="$4" current want="$4"
  current="$(defaults read "$domain" "$key" 2>/dev/null || echo "<unset>")"
  if [[ "$type" == "-bool" ]]; then
    [[ "$value" == "true" ]] && want=1 || want=0
  fi
  [[ "$current" == "$want" ]] && return
  echo "    $domain $key: $current -> $value"
  ((DRY_RUN)) && return
  defaults write "$domain" "$key" "$type" "$value"
  CHANGED+=("$domain")
}

# Appearance: dark mode (takes full effect after logout)
set_default NSGlobalDomain AppleInterfaceStyle -string Dark

# Keyboard: fast repeat, short delay before repeat
set_default NSGlobalDomain KeyRepeat        -int 2
set_default NSGlobalDomain InitialKeyRepeat -int 15

# Typing: no autocorrect or auto-capitalize (they mangle code and commands)
set_default NSGlobalDomain NSAutomaticSpellingCorrectionEnabled -bool false
set_default NSGlobalDomain NSAutomaticCapitalizationEnabled     -bool false

# Dock: auto-hide, small, on the right
set_default com.apple.dock autohide    -bool true
set_default com.apple.dock tilesize    -int 41
set_default com.apple.dock orientation -string right

# Finder: list view by default
set_default com.apple.finder FXPreferredViewStyle -string Nlsv

# Restart what changed so settings apply now
if ((${#CHANGED[@]})); then
  printf '%s\n' "${CHANGED[@]}" | grep -q com.apple.dock   && killall Dock   || true
  printf '%s\n' "${CHANGED[@]}" | grep -q com.apple.finder && killall Finder || true
fi
