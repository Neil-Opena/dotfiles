# AGENTS.md

Agent-agnostic instructions for AI coding assistants working with this repository.

## Repository Overview

Dotfiles repository managing a macOS development environment. User setup instructions live in README.md.

- **WezTerm** - Terminal at `home/.config/wezterm/wezterm.lua`
- **Herdr** - Agent multiplexer at `home/.config/herdr/config.toml` (auto-starts from `.zshrc`)
- **Neovim** - `home/.config/nvim_simple/` (linked to `~/.config/nvim`). Plugin specs in `lua/plugins/`
- **Tmux** - `home/.config/tmux/tmux.conf`. Prefix `Ctrl+Space`. Kept as fallback to herdr
- **Shell** - Zsh at `home/.zshrc`, Starship prompt at `home/.config/starship.toml`
- **Claude Code** - Settings, statusline and hooks in `home/.claude/`

## Bootstrap

`./bootstrap.sh` owns all symlinks and package installs. It is idempotent.

- New config file: add a `link` line to `bootstrap.sh`
- New Homebrew package or app: add it to `Brewfile`
- New macOS setting: add a `set_default` line to `macos.sh`
- Never commit personal data (emails, names, SSH key paths). The repo is public. Machine-specific values go in files bootstrap writes outside the repo: `~/.gitconfig.local`, `~/.gitconfig.personal`, `~/.config/dotfiles/local.env`
- Bootstrap prompts only in a terminal. When running it as an agent, pass answers as env vars (see the header of `bootstrap.sh`) or rely on saved answers
- Brewfile conditionals must read `HOMEBREW_*` env vars: Homebrew strips everything else
- Verify with `./bootstrap.sh --dry-run` (should list nothing to change once applied)

## Theme

Everything uses **Rose Pine Moon**:
- WezTerm: `config.color_scheme = "rose-pine-moon"`
- Neovim: `rose-pine/neovim` with `dark_variant = 'moon'` and transparency
- Herdr: `[theme] name = "rose-pine"`
- Tmux: pane borders use Rose Pine Moon muted `#6e6a86` (inactive) and iris `#c4a7e7` (active)
- Starship: minimal prompt using named terminal colors, so it follows the WezTerm scheme

When changing colors anywhere, use Rose Pine Moon values: base `#232136`, surface `#2a273f`, overlay `#393552`, muted `#6e6a86`, subtle `#908caa`, text `#e0def4`, love `#eb6f92`, gold `#f6c177`, rose `#ea9a97`, pine `#3e8fb0`, foam `#9ccfd8`, iris `#c4a7e7`.

## File Structure

```
.
├── home/                    # Mirrors ~ home directory structure
│   ├── .bashrc             # Bash config, also used on Windows Git Bash
│   ├── .gitconfig          # Shared git settings; includes ~/.gitconfig.local for identity
│   ├── .zshrc              # Zsh config (nvm, bun, starship, herdr auto-start)
│   ├── AGENTS.md           # Global agent instructions, linked for Claude, Codex, OpenCode
│   ├── .claude/            # Claude Code configs (individual files symlinked to ~/.claude/)
│   │   ├── hooks/          # herdr-agent-state.sh (reports agent state to herdr)
│   │   ├── settings.json
│   │   ├── settings.local.json # Gitignored machine-specific overrides
│   │   └── statusline-command.sh
│   └── .config/
│       ├── nvim_simple/    # Neovim config
│       │   ├── init.lua    # Loads vim_config, plugin, keys
│       │   └── lua/
│       │       ├── vim_config.lua # Leader, indentation, line numbers, search
│       │       ├── keys.lua       # Custom keymaps
│       │       ├── plugin.lua     # Lazy.nvim bootstrap
│       │       └── plugins/       # colorscheme, git, navigation, ui, treesitter, code-review
│       ├── git/ignore      # Global gitignore
│       ├── shell/common.sh # EDITOR, aliases, cargo: shared by zsh and bash
│       ├── herdr/config.toml
│       ├── tmux/tmux.conf
│       ├── wezterm/wezterm.lua
│       └── starship.toml
├── bootstrap.sh            # Idempotent setup: Brewfile, symlinks, agent instructions
├── Brewfile                # Every Homebrew package/app (keep in sync with installs)
├── macos.sh                # macOS defaults (dark mode, key repeat, dock, Finder)
├── AGENTS.md               # This file
├── CLAUDE.md -> AGENTS.md  # Symlink for Claude Code compatibility
└── README.md               # User-facing setup and usage docs
```

## Agent Configuration

**Project-level (this repo)**: `AGENTS.md`, with `CLAUDE.md` symlinked to it.

**Global (all projects)**: `home/AGENTS.md` holds universal quality standards, commit preferences and bug fix workflows. `bootstrap.sh` links it to `~/AGENTS.md`, `~/.claude/CLAUDE.md`, `~/.codex/AGENTS.md` and `~/.config/opencode/AGENTS.md`.

Claude Code files are symlinked individually from `home/.claude/` to `~/.claude/` because `~/.claude/` also holds runtime state (history.jsonl, debug/, session-env/, file-history/, cache/) that must not end up in the repo.

### Notification Hooks

Notification hooks (permission prompts, idle state, task completion) are removed since the herdr UI shows agent state. Re-enable in settings.json if running agents in the background:

```json
"hooks": {
  "Notification": [
    {
      "matcher": "permission_prompt",
      "hooks": [{
        "type": "command",
        "command": "osascript -e 'display notification \"Permission needed\" with title \"Claude Code\" sound name \"Tink\"'"
      }]
    },
    {
      "matcher": "idle_prompt",
      "hooks": [{
        "type": "command",
        "command": "osascript -e 'display notification \"Ready for input\" with title \"Claude Code\" sound name \"Morse\"'"
      }]
    }
  ],
  "Stop": [{
    "hooks": [{
      "type": "command",
      "command": "osascript -e 'display notification \"Task completed\" with title \"Claude Code\" sound name \"Glass\"'"
    }]
  }]
}
```

## Development Workflows

### Neovim

Structure of `home/.config/nvim_simple/`:
- `lua/vim_config.lua` - Core settings (leader=space, 2-space indent, hybrid line numbers, smart-case search)
- `lua/keys.lua` - Custom keymaps (Esc to save, Ctrl+a select all, paste preserving clipboard)
- `lua/plugin.lua` - Lazy.nvim bootstrap
- `lua/plugins/` - `colorscheme.lua` (Rose Pine), `git.lua` (Neogit + Gitsigns), `navigation.lua` (Oil + Snacks picker), `ui.lua` (which-key), `treesitter.lua`, `code-review.lua`

Key bindings:
- `<leader>e` - Oil file explorer
- `<leader>g` - Neogit
- `<leader>f` - File picker (Snacks)
- `<leader>s` - Text search (Snacks)
- `<leader>b` - Buffers (Snacks)
- `gd` - Jump to LSP definition

### Herdr

Prefix: `Ctrl+Space` (matches tmux). Tmux-style keys:
- `prefix + ?` - Help menu
- `prefix + shift+s` - Settings
- `prefix + c` - New tab
- `prefix + v` / `prefix + s` - Vertical / horizontal split
- `prefix + h/j/k/l` - Focus pane
- `prefix + w` - Workspace picker
- `prefix + g` - Goto
- `prefix + shift+r` - Reload config

`agent_panel_sort = "spaces"` groups agents by workspace. Default config: `herdr --default-config`.

### Tmux

Prefix: `Ctrl+Space`. `prefix + r` reloads, `v`/`s` split (keeping path), vim-style copy mode (v/V/y). Plugins via tpm: vim-tmux-navigator and catppuccin/tmux (status line only; pane borders are Rose Pine). Passthrough enabled for the Kitty graphics protocol, extended keys in CSI-u format.

### Shell

Shared EDITOR, aliases and guarded cargo setup live in `home/.config/shell/common.sh`, sourced by both `.zshrc` and `.bashrc`. Put new aliases there, not in either rc file. `.bashrc` stays minimal and portable for Windows Git Bash.

Zsh with Starship, nvm, Bun, direnv, zsh-autosuggestions (`Ctrl+f` accepts) and zsh-syntax-highlighting. Herdr auto-starts unless already inside it.

## No Build/Test Commands

This is a dotfiles repository. No compilation, linting, or test commands. Changes apply by:
- Neovim: restart, or `:Lazy sync` for plugin changes
- WezTerm: reloads config automatically
- Herdr: `herdr server reload-config` or `prefix + shift+r`
- Tmux: `prefix + r`
- Shell: `source ~/.zshrc` or open a new terminal
