# dotfiles

Personal macOS configuration managed with [GNU Stow](https://www.gnu.org/software/stow/).

## Packages

| Package | Description | Target |
|---------|-------------|--------|
| `claude` | [Claude Code](https://claude.com/claude-code) status line script | `~/.claude/statusline.sh` |
| `aerospace` | [AeroSpace](https://github.com/nikitabobko/AeroSpace) tiling window manager | `~/.config/aerospace/` |
| `git` | Git config, global ignore | `~/.gitconfig`, `~/.gitignore_global`, `~/.config/git/` |
| `ghostty` | [Ghostty](https://ghostty.org/) terminal emulator | `~/.config/ghostty/` |
| `herdr` | [Herdr](https://herdr.dev/) terminal workspace manager for coding agents | `~/.config/herdr/` |
| `karabiner` | [Karabiner-Elements](https://karabiner-elements.pqrs.org/) key remapping | `~/.config/karabiner/` |
| `zed` | [Zed](https://zed.dev/) settings and keymap | `~/.config/zed/settings.json`, `~/.config/zed/keymap.json` |
| `pi` | [Pi](https://github.com/earendil-works/pi-mono) settings and extensions | `~/.pi/agent/` |
| `zsh` | ZSH config (oh-my-zsh, editor, prompt, Node via Vite+) | `~/.zshrc` |

### Agent setup

Global agent rules, the Claude `scout` and `worker` agent files, role rules,
and `agent-role` come from [ronalson/vaibes](https://github.com/ronalson/vaibes).
From a vaibes clone, install them with `python3 install.py claude grok pi`.
Skills install with `npx skills add ronalson/vaibes`.

Beyond stow packages, the repo also carries:

- `Brewfile` — every CLI tool, app and font (`brew bundle`)
- `Brewfile.ignore` — Homebrew packages deliberately left unmanaged, so
  `verify.sh` doesn't report them as untracked
- `macos/` — system preferences (`defaults.sh`) and Dock layout (`dock.sh`)
- `bootstrap.sh` — one-shot new-machine setup
- `packages.sh` — the stow packages to link (read by `install.sh`,
  `bootstrap.sh` and `verify.sh`)
- `verify.sh` — read-only report of where this machine differs from the repo
- `MIGRATION.md` — manual checklist for what automation can't cover (keys, auth, licenses)

## New machine setup

```bash
git clone https://github.com/ronalson/dotfiles ~/Code/dotfiles
cd ~/Code/dotfiles
./bootstrap.sh
```

It runs: Homebrew → Brewfile → stow → oh-my-zsh → Node, npm and pnpm from
[Vite+](https://viteplus.dev) → Jupyter kernels for the Zed REPL → macOS
defaults + Dock.

Then follow [MIGRATION.md](MIGRATION.md) for the manual steps.

## Checking a machine

```bash
./verify.sh
```

Run it after pulling changes made on another machine. It reports, without
changing anything:

- commits on the remote that haven't been pulled, uncommitted changes, and
  whether the secret-scanning pre-commit hook is enabled
- files from the packages in `packages.sh` that aren't symlinked, or that a
  real file is blocking
- entries in the Brewfile that aren't installed, or whose app
  exists in `/Applications` but isn't managed by Homebrew
- Homebrew packages installed here but missing from that Brewfile, and
  available updates (warnings only)
- oh-my-zsh and its plugins, and Node (`vp env doctor`)
- macOS preferences that differ from `macos/defaults.list`
- the machine-specific files and auth from MIGRATION.md

Each problem comes with the command that fixes it. It exits 1 when any check
fails.

## Prerequisites (stow-only setup)

- [Homebrew](https://brew.sh/)
- [GNU Stow](https://formulae.brew.sh/formula/stow) (`brew install stow`)

## Setup

```bash
# 1. Clone this repo
git clone <repo-url> ~/Code/dotfiles
cd ~/Code/dotfiles

# 2. Stow every package listed in packages.sh
./install.sh
```

### Stow a specific package

```bash
./install.sh git
./install.sh aerospace
```

### Preview changes without applying

```bash
./install.sh --dry aerospace
```

### Remove symlinks

```bash
./install.sh --delete aerospace
```

## How it works

Each top-level directory is a stow package. The internal structure mirrors `$HOME`:

```
dotfiles/
├── aerospace/
│   └── .config/aerospace/
│       ├── aerospace.toml                   → ~/.config/aerospace/aerospace.toml
│       └── toggle-split.sh                  → ~/.config/aerospace/toggle-split.sh
├── claude/
│   └── .claude/statusline.sh                → ~/.claude/statusline.sh
├── karabiner/
│   └── .config/karabiner/                   → ~/.config/karabiner/ (whole directory)
├── ghostty/
│   └── .config/ghostty/config.ghostty       → ~/.config/ghostty/config.ghostty
├── herdr/
│   └── .config/herdr/config.toml            → ~/.config/herdr/config.toml
├── zed/
│   └── .config/zed/
│       ├── keymap.json                      → ~/.config/zed/keymap.json
│       └── settings.json                    → ~/.config/zed/settings.json
└── zsh/
    └── .zshrc                               → ~/.zshrc
```

Stow runs with `--no-folding`, creating file-level symlinks. This keeps directories like `~/.config/zed/` intact while only symlinking the files we version.

The exception is `karabiner`: Karabiner only notices config changes when the whole `~/.config/karabiner` directory is a symlink, and it replaces a symlinked `karabiner.json` with a regular file when it saves. That package is stowed without `--no-folding` (see `stow_flags` in `packages.sh`), and Karabiner's `automatic_backups/` and `assets/` are gitignored inside it.

## Adding a new config

```bash
# 1. Create the package directory mirroring the home path
mkdir -p new-package/.config/app/

# 2. Copy the config in
cp ~/.config/app/config.toml new-package/.config/app/

# 3. Stow it (--adopt replaces the original file with a symlink)
stow --no-folding --adopt --target=$HOME new-package

# 4. Commit
git add new-package/ && git commit -m "Add new-package config"
```

## Karabiner key mappings

Mappings are edited in Karabiner-Elements' settings, which rewrites `karabiner.json` on every change. Since `~/.config/karabiner` links into the repo, those changes appear directly in `git diff`.

| Trigger | Action |
|---------|--------|
| Caps Lock (held) | Activates hyper-mode layer |
| Caps Lock (tap) | Escape |
| Hyper + `h` `j` `k` `l` | Arrow keys (vim-style) |
| Hyper + `=` | Fn+F12 |

**Home-row chords** (minimal, typing-safe):

| Left hand | Right hand | Modifier |
|-----------|------------|----------|
| `f+d` | `j+k` | Option |
| `f+s` | `j+l` | Option+Shift |

Notes:
- Single-key home-row mod-tap mappings were removed due repeat/drop issues under fast rolling typing in Karabiner.
- These are explicit simultaneous chords only; normal home-row letters remain untouched.
- Chords send original letters if chorded keys are released without being used as modifiers.

## Claude Code status line

`claude/.claude/statusline.sh` renders a two-line status line from the JSON that Claude Code sends on stdin. It needs `jq`, `git`, and a [Nerd Font](https://www.nerdfonts.com/) for the pie icons.

`~/.claude/settings.json` is not versioned, so on a new machine add the entry by hand:

```json
"statusLine": {
  "type": "command",
  "command": "bash ~/.claude/statusline.sh"
}
```

Line 1 example:

```
Opus 5.5 [medium] | [==--------] 50k/200k (25%) | 󰪟 13% (4h30m) | ✗ main (+42, -10)
```

Each segment is dropped when its input field is missing, and `|` separators appear only between segments that are shown.

| Segment | Source | Rules |
|---------|--------|-------|
| Model | `.model.display_name` | Bold cyan |
| Effort | `.effort.level` | Blue, in brackets |
| Context | `.context_window.used_percentage`, `.context_window.context_window_size` | See below |
| 5h limit | `.rate_limits.five_hour.used_percentage`, `.rate_limits.five_hour.resets_at` | See below |
| Git | `git` in `.workspace.current_dir` | See below |

**Context.** A 10-slot bar where each `=` is 10% of the window, rounded down (9% shows no `=`). Tokens used are `used_percentage × context_window_size`, shown as `k`/`M`. The bar, count, and percentage are colored by absolute tokens used, so the colors mean the same thing across window sizes:

| Tokens used | Color |
|-------------|-------|
| under 30k | grey |
| 30k – 120k | green |
| 120k – 360k | yellow |
| 360k – 600k | orange |
| over 600k | red |

Without `context_window_size`, only the uncolored bar and percentage are shown.

**5h limit.** A pie icon (`nf-md-circle_slice_1`–`_8`, U+F0A9E–U+F0AA5) fills in eighths, rounded up; 0% still shows one slice. The countdown to `resets_at` (epoch seconds or ISO 8601) shows as `XhYm`. The whole segment is colored by usage:

| 5h usage | Color |
|----------|-------|
| under 50% | green |
| 50% – 74% | yellow |
| 75% – 89% | orange |
| 90% and up | red |

**Git.** Hidden outside a repo. A green `✓` means a clean tree; a red `✗` means any change, including untracked files. The branch is magenta. `(+N, -N)` counts staged and unstaged line changes against `HEAD` (untracked files are not counted), with `+` green and `-` red, and is hidden when both are zero.

Line 2 is a single black `·` that separates the status line from Claude Code's mode indicator. Claude Code trims blank lines, so the line needs visible content.

## Global npm packages

Global npm packages go through Vite+ (`vp install -g`, `vp remove -g`,
`vp update -g`, `vp list -g`), which keeps them across Node versions. `.zshrc`
refuses `npm -g` and `pnpm -g` typed in the shell, since those would install
into a single Node version's directory.

## Secret scanning

`.githooks/pre-commit` runs [betterleaks](https://github.com/betterleaks/betterleaks)
on staged changes and blocks a commit that adds a secret. `bootstrap.sh` enables it
for the clone; on an existing clone run:

```bash
git config core.hooksPath .githooks
```

For a false positive, add a `betterleaks:allow` comment to the line, or add the
finding's fingerprint to `.betterleaksignore`.
