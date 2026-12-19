# Dotfiles

Personal macOS development environment configuration. Unified VSCode Dark+ theme across terminal, editor, and shell.

## What's Included

- **Neovim** - Two configs available: `nvim` (full LazyVim) and `nvim_simple` (minimal lean setup)
- **Tmux** - Terminal multiplexer with vim-style navigation
- **Ghostty** - Terminal emulator
- **Herdr** - Agent multiplexer with tmux-style keybindings
- **Shell** - Zsh with Starship prompt
- **Claude Code** - Settings, hooks, and agent instructions

## Setup

```bash
git clone git@github.com:Neil-Opena/dotfiles.git ~/Documents/Personal/dotfiles
cd ~/Documents/Personal/dotfiles && ./bootstrap.sh
```

**When to run `./bootstrap.sh`:** on a new Mac, after pulling changes from another machine, or any time something feels off. It is safe to re-run. It only fills in what is missing and never upgrades packages. Add `--dry-run` to see what it would change first.

**What it does:**
1. Installs Homebrew if missing, then everything in `Brewfile` (`brew bundle --no-upgrade`)
2. Links `~/.dotfiles` to this repo, so configs and scripts have one stable path
3. Symlinks every config (zsh, nvim, ghostty, tmux, wezterm, herdr, starship, Claude Code) into `~`. A real file already in the way is moved to `<file>.bak`
4. Links `home/AGENTS.md` as the global instructions for Claude (`~/.claude/CLAUDE.md`), Codex (`~/.codex/AGENTS.md`) and OpenCode
5. Installs tpm, nvm + Node LTS, Bun and Claude Code if missing

**Keeping it reproducible:** installed something with `brew install`? Add it to `Brewfile`. New config file? Add a `link` line to `bootstrap.sh`. `brew bundle cleanup --file=Brewfile` lists what is installed but not in the Brewfile.

Neovim config defaults to `nvim_simple`. Use `NVIM_CONFIG=nvim ./bootstrap.sh` for the full LazyVim one.

## Key Features

### Unified Theme

VSCode Dark+ theme across entire stack:
- Neovim colorscheme
- Tmux pane borders
- Ghostty terminal palette
- Starship prompt colors

### Seamless Navigation

`Ctrl+h/j/k/l` navigates between Neovim and Tmux panes without switching mental models.

### Dual Neovim Configs

Switch between full-featured LazyVim (`nvim`) and minimal lean setup (`nvim_simple`):

```bash
# Switch to minimal config
ln -sfn ~/.dotfiles/home/.config/nvim_simple ~/.config/nvim

# Switch back to full config
ln -sfn ~/.dotfiles/home/.config/nvim ~/.config/nvim
```

## Usage

### Neovim

**nvim (LazyVim):**
- Leader: `Space`
- File explorer: `<leader>e`
- Find files: `<leader>ff`
- Live grep: `<leader>sg`

LazyVim keymaps: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua

**nvim_simple:**
- Leader: `Space`
- File explorer: `<leader>e` (Oil.nvim)
- Git: `<leader>g` (Neogit)
- Find files: `<leader>f`
- Search text: `<leader>s`
- Buffers: `<leader>b`

### Tmux

Prefix: `Ctrl+Space`

- `prefix + r` - Reload config
- `prefix + v` - Vertical split
- `prefix + s` - Horizontal split
- `Ctrl+h/j/k/l` - Navigate panes (works with Neovim)
- `prefix + [` - Copy mode

### Herdr

Prefix: `Ctrl+Space` (matches Tmux)

- `prefix + ?` - Help
- `prefix + c` - New tab
- `prefix + v` - Vertical split
- `prefix + s` - Horizontal split
- `prefix + h/j/k/l` - Navigate panes
- `prefix + w` - Workspace picker
- `prefix + shift+r` - Reload config

### Shell

Starship prompt active by default. NVM and Bun loaded automatically (if installed).

## Customization

### Local Overrides

Create `~/.claude/settings.local.json` for machine-specific Claude Code settings without affecting version control.

### Theme Switching

Alternative themes available in `starship.toml`:
- `vscode_dark_plus` (active)
- `catppuccin_mocha`
- `kanagawa`
- `gruvbox_dark`

Change line 29 in `starship.toml` to switch.

### Tmux Plugins

Install Tmux plugins after setup:
1. Open Tmux
2. Press `prefix + I` (capital i) to install plugins via tpm

## Troubleshooting

### Symlinks not working

Check target paths match your clone location:
```bash
readlink ~/.zshrc  # Should point to your dotfiles/home/.zshrc
```

### Neovim plugins not loading

Run `:Lazy sync` inside Neovim to install/update plugins.

### Tmux prefix not responding

Check for conflicting keybindings. Default prefix is `Ctrl+Space`, not `Ctrl+b`.

### Colors look wrong

Ensure terminal supports true color:
```bash
# Should show smooth color gradient
curl -s https://raw.githubusercontent.com/JohnMorales/dotfiles/master/colors/24-bit-color.sh | bash
```

## Structure

```
.
├── home/
│   ├── .bashrc
│   ├── .zshrc
│   ├── .claude/          # Claude Code configs
│   └── .config/
│       ├── nvim/         # Full LazyVim config
│       ├── nvim_simple/  # Minimal lean config
│       ├── ghostty/
│       ├── tmux/
│       ├── wezterm/
│       ├── herdr/
│       └── starship.toml
├── bootstrap.sh          # One-command machine setup (safe to re-run)
├── Brewfile              # Every Homebrew package and app
├── CLAUDE.md             # Agent instructions
└── README.md             # This file
```

## Working with Claude Code

### Project Memory (CLAUDE.md)

Every project should have project-level `CLAUDE.md` file at repo root. This file contains collective learnings from all agent sessions.

**What belongs in project CLAUDE.md:**
- Project overview and purpose
- Repository structure and file organization
- Domain terminology and concepts
- How critical components work
- End-to-end testing workflows
- Project conventions (naming, patterns, architecture decisions)
- Common pitfalls and mistakes to avoid

**Make it verbose.** Unlike global CLAUDE.md (short quality rules), project memory should be detailed. Every time agent does something wrong:
1. Correct the behavior
2. Ask agent to update CLAUDE.md with the learning
3. Future sessions won't repeat the mistake

**Example workflow:**
```
You: "Don't use `any` types in TypeScript. Update CLAUDE.md to remember this."
Agent: *Updates project CLAUDE.md with TypeScript conventions section*
```

### Token Optimization with Skills

As project CLAUDE.md grows, extract conditional information into project-level skills.

**Conditional information** = only needed in specific contexts:
- E2E testing steps (only when making changes, not answering questions)
- Deployment workflows (only when shipping)
- Database migration process (only when touching schema)

**Keep in CLAUDE.md** = always relevant:
- Project structure
- Core architecture patterns
- Critical gotchas

**Extraction workflow:**
```
You: "CLAUDE.md is 500 lines. Let's extract the end-to-end testing instructions into a project-level skill."
Agent: *Creates skill at .claude/skills/e2e-testing/, moves instructions, updates CLAUDE.md*
```

Agent only loads skill when needed, saving tokens on every other request.

See: https://github.com/anthropics/claude-code for skills documentation.

## Related Tools

Claude Code ecosystem tools for enhanced agent workflows:

- **[lavish-axi](https://github.com/kunchenguid/lavish-axi)** - CLI for creating rich, reviewable HTML artifacts from agent responses. Annotate elements, edit Mermaid diagrams interactively, send visual feedback without screenshots.

- **[no-mistakes](https://github.com/kunchenguid/no-mistakes)** - Git validation proxy that intercepts pushes, runs AI-powered checks in isolated worktree, auto-fixes mechanical issues, escalates judgment calls. Only forwards to remote after all checks pass.

- **[gnhf](https://github.com/kunchenguid/gnhf)** - Overnight agent orchestrator for autonomous code improvements. Each iteration makes one small committed change. Wake up to completed branch with full work log.

- **[treehouse](https://github.com/kunchenguid/treehouse)** - Manages pool of reusable git worktrees for efficient multi-task workflows. Instant isolation, preserved dependencies, conflict-free operations. Ideal for AI agent workflows.

- **[firstmate](https://github.com/kunchenguid/firstmate)** - Agent crew orchestration system. Single first mate agent spawns autonomous crewmates working in parallel worktrees. Coordinate multiple simultaneous tasks through one interface.

- **[OpenSuperWhisper](https://github.com/starmel/OpenSuperWhisper)** - Open source voice-to-text transcription tool.

## License

Personal dotfiles. Use at your own risk.
