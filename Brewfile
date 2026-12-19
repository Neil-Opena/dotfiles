# Everything Homebrew should install. Applied by ./bootstrap.sh (brew bundle).
# Installed something new by hand? Add it here so the next machine gets it too.
# See what's installed but not listed: brew bundle cleanup --file=Brewfile

# Shell
brew "starship"
brew "zsh-autosuggestions"
brew "zsh-syntax-highlighting"
brew "direnv"
brew "gum"        # prompts in bootstrap.sh

# Editor + terminal multiplexers
brew "neovim"
brew "tree-sitter-cli"
brew "tmux"
brew "herdr"

# CLI tools
brew "git"
brew "gh"
brew "lazygit"
brew "ripgrep"
brew "uv"
brew "cargo-binstall"
brew "yt-dlp"
brew "ffmpeg"
brew "imagemagick"
brew "potrace"
brew "pillow"

# Mobile dev: only if you said yes in bootstrap (set from DOTFILES_MOBILE)
if ENV["HOMEBREW_DOTFILES_MOBILE"] == "1"
  brew "openjdk@17"
  brew "cocoapods"
  brew "fastlane"
  brew "watchman"
  brew "xcodegen"
  brew "asc"
end

# Fonts (skipped if already installed by hand)
cask "font-hack-nerd-font" unless Dir.glob(File.expand_path("~/Library/Fonts/HackNerdFont-*")).any?

# Apps
cask "wezterm"
cask "hammerspoon"
cask "opensuperwhisper"
cask "basictex"
