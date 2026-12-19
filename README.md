# Dotfiles

Personal macOS development environment. WezTerm + herdr + Neovim, Rose Pine Moon everywhere.

## What's Included

- **WezTerm** - Terminal emulator
- **Herdr** - Agent multiplexer with tmux-style keys (auto-starts in every shell)
- **Neovim** - Minimal config (`nvim_simple`): Oil, Snacks picker, Neogit, which-key
- **Tmux** - Fallback multiplexer with vim-style navigation
- **Shell** - Zsh with Starship prompt
- **Claude Code** - Settings, statusline, herdr hook, and global agent instructions

## Setup

```bash
git clone git@github.com:Neil-Opena/dotfiles.git ~/Documents/Personal/dotfiles
cd ~/Documents/Personal/dotfiles && ./bootstrap.sh
```

**When to run `./bootstrap.sh`:** on a new Mac, after pulling changes from another machine, or any time something feels off. It is safe to re-run. It only fills in what is missing and never upgrades packages. Add `--dry-run` to see what it would change first.

**First run asks a few questions** (arrow keys via `gum`): your git name, work email, personal email, which folders use the personal email plus its SSH key, and whether to install mobile dev tools. Answers stay on the machine, never in the repo: `~/.gitconfig.local`, `~/.gitconfig.personal` and `~/.config/dotfiles/local.env`. Later runs skip the questions. To redo them, delete those files and re-run.

No terminal (an agent or script running it)? It never prompts. Pass answers as env vars instead: `GIT_NAME`, `GIT_EMAIL`, `GIT_EMAIL_PERSONAL`, `GIT_PERSONAL_SSH_KEY`, `GIT_PERSONAL_DIRS`, `DOTFILES_MOBILE=1`.

**What it does:**
1. Installs Homebrew if missing, asks the questions above, then installs everything in `Brewfile` (`brew bundle --no-upgrade`)
2. Links `~/.dotfiles` to this repo, so configs and scripts have one stable path
3. Symlinks every config (zsh, git, nvim, wezterm, herdr, tmux, starship, Claude Code) into `~`. A real file already in the way is moved to `<file>.bak`
4. Links `home/AGENTS.md` as the global instructions for Claude (`~/.claude/CLAUDE.md`), Codex (`~/.codex/AGENTS.md`) and OpenCode
5. Applies macOS settings from `macos.sh` (dark mode, key repeat, dock, Finder)
6. Installs tpm, nvm + Node LTS, Bun and Claude Code (native installer, to `~/.local/bin`, updates itself) if missing
7. Lists brew packages installed here but missing from `Brewfile` (report only, never removes)

**Keeping it reproducible:** installed something with `brew install`? Add it to `Brewfile`. New config file? Add a `link` line to `bootstrap.sh`. `brew bundle cleanup --file=Brewfile` lists what is installed but not in the Brewfile.

## Usage

### Neovim

- Leader: `Space`
- File explorer: `<leader>e` (Oil)
- Git: `<leader>g` (Neogit)
- Find files: `<leader>f`
- Search text: `<leader>s`
- Buffers: `<leader>b`
- `Esc` in insert mode also saves

### Herdr

Prefix: `Ctrl+Space`

- `prefix + ?` - Help
- `prefix + c` - New tab
- `prefix + v` - Vertical split
- `prefix + s` - Horizontal split
- `prefix + h/j/k/l` - Navigate panes
- `prefix + w` - Workspace picker
- `prefix + shift+r` - Reload config

### Tmux

Prefix: `Ctrl+Space`

- `prefix + r` - Reload config
- `prefix + v` / `prefix + s` - Splits
- `Ctrl+h/j/k/l` - Navigate panes (works with Neovim)
- `prefix + [` - Copy mode
- `prefix + I` - Install plugins (first run)

### Shell

Starship prompt, autosuggestions (`Ctrl+f` to accept), syntax highlighting. NVM and Bun loaded automatically.

Aliases and `EDITOR` live in `home/.config/shell/common.sh`, shared by zsh and bash. On Windows Git Bash, copy `.bashrc` and `common.sh` to the same places in your home folder.

## Theme

Rose Pine Moon: WezTerm `color_scheme`, Neovim `rose-pine` (moon variant), herdr `rose-pine` theme, tmux pane borders. Starship uses named colors so it follows the terminal scheme.

## Customization

Create `~/.claude/settings.local.json` for machine-specific Claude Code settings. It is gitignored.

## Troubleshooting

- **Symlink missing or wrong:** run `./bootstrap.sh --dry-run` to see what is off, then `./bootstrap.sh`
- **Neovim plugins not loading:** run `:Lazy sync` inside Neovim
- **Tmux prefix not responding:** prefix is `Ctrl+Space`, not `Ctrl+b`

## Retired

Removed configs, kept in git history. Restore one with `git checkout <commit> -- <path>`:

| Config | Path | Last commit with it |
|---|---|---|
| Ghostty terminal | `home/.config/ghostty/` | `cadbbfc` |
| Warp themes | `.warp-themes/` | `cadbbfc` |
| LazyVim Neovim config | `home/.config/nvim/` | `cadbbfc` |
| Caveman mode hooks | `home/.claude/hooks/caveman-*` | `cadbbfc` |

## Why not Nix?

Considered (Kun Chen's nix-darwin + home-manager setup). Skipped: with one Mac, its main gains (rollback, pinned versions, auto-removal) add little over bootstrap + Brewfile + git, and apps and mobile tools would still come from Homebrew. Don't run it alongside bootstrap: two package lists drift, and Nix's `zap` cleanup uninstalls anything it doesn't know about. Revisit as a full replacement if you have 2+ Macs that must match exactly or start using Linux dev machines.

## Structure

```
.
├── home/
│   ├── .zshrc
│   ├── .bashrc
│   ├── .gitconfig        # Shared git settings (identity lives in ~/.gitconfig.local)
│   ├── AGENTS.md         # Global agent instructions
│   ├── .claude/          # Claude Code configs
│   └── .config/
│       ├── nvim_simple/  # Neovim config
│       ├── shell/        # Aliases + EDITOR shared by zsh and bash
│       ├── wezterm/
│       ├── herdr/
│       ├── tmux/
│       └── starship.toml
├── bootstrap.sh          # One-command machine setup (safe to re-run)
├── Brewfile              # Every Homebrew package and app
├── macos.sh              # macOS system settings (run by bootstrap)
├── AGENTS.md             # Agent instructions for this repo (CLAUDE.md links here)
└── README.md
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
