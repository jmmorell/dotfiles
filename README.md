# dotfiles

Personal configuration for my Linux (Xubuntu) and macOS setups, managed with [GNU Stow](https://www.gnu.org/software/stow/).

## What's inside

| Package    | Links to                  | Notes                                 |
|------------|---------------------------|---------------------------------------|
| `bash`     | `~/.bashrc`               | Ubuntu defaults + a few aliases       |
| `zsh`      | `~/.zshrc`, `~/.zsh/`     | Own prompt, aliases and history; Oh My Zsh if installed (see below) |
| `vim`      | `~/.vimrc`                | vim-plug, `vim-one` light theme       |
| `kitty`    | `~/.config/kitty/`        | JetBrains Mono, light theme           |
| `ghostty`  | `~/.config/ghostty/`      | JetBrains Mono, Atom One Light theme, middle-click paste, left Option as Alt, restores windows |
| `rex`      | `~/.config/rex/`          | macOS only: same tab and split keys, font and theme as Ghostty (see below) |
| `karabiner`| `~/.config/karabiner/`    | macOS only: Linux-style shortcuts (see below) |
| `linux`, `macos` | `~/.config/ghostty/os.ghostty` | Settings that differ between systems: Ghostty font size and split keys (Win+Alt+arrows to move, Win+Ctrl+arrows to resize, as Cmd on macOS) |
| `git`      | `~/.gitconfig`            | Identity + `gh` as credential helper  |
| `claude`   | `~/.claude/settings.json`, `~/.claude/statusline-command.sh`, `~/.claude/skills/` | Claude Code settings, status line and my own skills (see below) |
| `githooks` | —                         | gitleaks pre-commit hook for this repo |

## Using it yourself

These settings are tailored to my own needs. Feel free to look around and take whatever is useful to you.

If you run `install.sh`, review the packages first and link only the ones you want. `git/.gitconfig` contains my name and email: change the `[user]` section, or override it in `~/.gitconfig.local`.

## Install

```sh
git clone https://github.com/jmmorell/dotfiles.git ~/dotfiles
~/dotfiles/install.sh            # the packages for this OS
~/dotfiles/install.sh zsh vim    # or just some
```

By default it links:

- **Linux:** `bash zsh vim kitty ghostty git claude linux`
- **macOS:** `zsh vim ghostty rex karabiner git claude macos`

Selecting `ghostty` also links `linux` or `macos`, whichever matches.

`install.sh` links the packages with Stow, enables the gitleaks pre-commit hook and lists missing optional dependencies. It's safe to re-run.

Stow never overwrites existing files. If `~/.bashrc` or another target already exists, the script lists the conflicts and stops without linking anything. Back up or remove those files, then re-run.

`~/.config` and `~/.claude` are always created as real directories, so apps never write into this repo.

### Dependencies

- `stow`, `git`, [`gh`](https://cli.github.com/)
- [Oh My Zsh](https://ohmyz.sh/) for `zsh` (optional; not used on macOS)
- `curl` for vim: [vim-plug](https://github.com/junegunn/vim-plug) and plugins install themselves the first time vim starts
- [kitty](https://sw.kovidgoyal.net/kitty/), [Ghostty](https://ghostty.org/) and [JetBrains Mono](https://www.jetbrains.com/lp/mono/)
- [gitleaks](https://github.com/gitleaks/gitleaks) ≥ 8.19 for the pre-commit hook

## Local overrides

Machine-specific settings and secrets go in untracked files, loaded last so they override the tracked config:

| File                 | Loaded by        |
|----------------------|------------------|
| `~/.bashrc.local`    | `.bashrc`        |
| `~/.zshrc.local`     | `.zshrc`         |
| `~/.gitconfig.local` | `.gitconfig` (`[include]`) |
| `~/.config/ghostty/local.ghostty` | `config.ghostty` (`config-file`) |

Installers that append to `~/.bashrc` or `~/.zshrc` still write into the tracked files, so review `git diff` before committing.

## zsh

The same `.zshrc` works on Linux and macOS. Ctrl+D on an empty line doesn't close the shell; type `exit`. It loads Oh My Zsh if installed, otherwise just `compinit`, and then the files in `~/.zsh/`:

- `prompt.zsh`: path, git branch (`*` unstaged, `+` staged, `↑`/`↓` ahead/behind), exit status, duration over 5 s, and date/time on the right.
- `aliases.zsh`: `ls` as a long listing with human-readable sizes and type markers; `la` adds hidden files.
- `history.zsh`: 5000 timestamped commands, saved immediately but not shared with tabs already open; `h [text]` lists or searches them.
- `completion.zsh`: Tab opens a menu you can move through with the arrow keys, case-insensitive (needs `compinit`).
- `permisos.zsh`: macOS only; warns when you `cd` into a folder that macOS blocks for the terminal (Privacy & Security → Files & Folders).
- `fzf.zsh`: [fzf](https://github.com/junegunn/fzf) lists for history (Ctrl+R), files (Ctrl+T) and directories (Alt+C), the last two with a preview, if installed (`brew install` / `apt install`).
- `plugins.zsh`: loads [zsh-autosuggestions](https://github.com/zsh-users/zsh-autosuggestions) and [zsh-syntax-highlighting](https://github.com/zsh-users/zsh-syntax-highlighting) if installed (`brew install` / `apt install`), with colors tuned for a light theme. Suggestions come from history, then from completion. Load it last.
- `tty.zsh`: Linux text consoles only (see below).
- `terminal.zsh`: before each prompt, turns off mouse, focus and keyboard modes left on by a dropped `ssh` or a crashed program.

## Linux text consoles (ttys)

`zsh/.zsh/tty.zsh` only acts when `$TERM` is `linux`. It applies the One Dark palette at login, adds `paleta <name>` to change the 16 console colours (`paleta reset` restores them) and starts Claude Code with its dark ANSI theme.

These related settings live outside `$HOME` or are rewritten by Xfce, so `install.sh` does not apply them:

- **Black screen with only the cursor when returning from a tty to Xfce (NVIDIA):** make the compositor use `xpresent`:

  ```sh
  xfconf-query -c xfwm4 -p /general/vblank_mode -n -t string -s xpresent
  ```

  Then log out and back in.

- **Larger console font:** run `./console-font.sh` (Terminus 12x24; needs `sudo`). For another size: `./console-font.sh 14x28`.

- **Mouse in the ttys:** `sudo apt install gpm`. Drag to copy, middle-click to paste. Vim gets the clicks too: hold Shift to select text there.

  Left-handed (swaps the left and right buttons):

  ```sh
  sudo sed -i "s/^append=.*/append='-B 321'/" /etc/gpm.conf && sudo systemctl restart gpm
  ```

## Login message (SSH)

`motd/20-sysinfo` adds a random ASCII cat and a system summary (uptime, load, memory, disks, IP and failed services) to Ubuntu's login message. `motd/` is not a Stow package: run `./motd.sh` (needs `sudo`). It copies the script to `/etc/update-motd.d/` and disables Ubuntu's help links; the version and the update notices stay. Re-run it after editing the script.

- **Add a cat:** append it to the list in `cats()`, after a blank line. Any height, up to 36 columns wide, with no blank lines inside. To preview cat number 7: `sh motd/20-sysinfo 7`.
- **Undo:** `sudo rm /etc/update-motd.d/20-sysinfo && sudo chmod +x /etc/update-motd.d/10-help-text`.

The ttys don't show it, because applying the palette at login clears the screen.

## GRUB theme

`grub/onedark/` is a minimal GRUB theme with the One Dark palette and Terminus Bold, sized for 1024x768. `grub/` is not a Stow package: run `./grub-theme.sh` (needs `sudo`). It converts the fonts, copies the theme to `/boot/grub/themes/onedark/`, sets `GRUB_THEME` and `GRUB_GFXMODE` in `/etc/default/grub` (previous file kept as `/etc/default/grub.bak`) and runs `update-grub` when the config or the font files change. Re-run it after editing the theme.

The script is for Debian/Ubuntu (`update-grub`, `/boot/grub/`) and needs `python3` and the Terminus console fonts in `/usr/share/consolefonts/` (package `console-setup-linux`, installed by default). Positions are percentages, but font sizes and item height are in pixels.

GRUB draws text without antialiasing, so vector fonts like JetBrains Mono come out with uneven strokes at small sizes; a bitmap font stays crisp. `grub-mkfont` cannot read console fonts, so `grub/psf2bdf.py` converts them to BDF first.

GRUB can only use the modes the graphics card's UEFI firmware offers, not the monitor's: `videoinfo` in the GRUB console (`c`) lists them. On my GTX 1050 Ti that is 800x600 and 1024x768, so the script sets `GRUB_GFXMODE=1024x768,auto` and the monitor stretches the 4:3 picture to 16:9. For another mode: `./grub-theme.sh 1920x1080` (the theme will then look smaller).

To go back to the default look, remove the `GRUB_THEME=` line (and set `GRUB_GFXMODE=auto`) and run `sudo update-grub`.

## Claude Code

Only `settings.json`, `statusline-command.sh` and my own skills in `skills/` are tracked. The status line shows the folder, git branch, model, effort, context used, 5-hour and 7-day limits, and estimated session cost; it needs `jq`. `.gitignore` allow-lists `settings.json`, `statusline-command.sh`, `CLAUDE.md`, `keybindings.json`, `agents/`, `commands/` and `skills/` under `claude/.claude/`. Credentials, transcripts and caches in `~/.claude` are never committed.

When the `claude` package is selected, `install.sh` also:

- installs the plugins enabled in `settings.json` (needs the `claude` CLI; always the current versions);
- copies Cloudflare's [security-audit](https://github.com/cloudflare/security-audit-skill) skill to `~/.claude/skills/`, pinned to a commit. To update it, review the changes upstream, bump `SKILL_COMMIT` in `install.sh` and re-run. Local edits to the copy are lost when the commit changes.

If either step fails, it prints a warning and carries on.

My own skills live in `claude/.claude/skills/`, and stow links each one into `~/.claude/skills/`, which `install.sh` keeps a real directory so that copied skills never land in this repo:

- `ontology-audit`: audits a codebase for code that works around a mismatch between what a domain concept is and how the code models it, grouped by root cause. Run it with `/ontology-audit`.
- `code-smells`: scans a codebase, or one path, for Fowler's code smells and ranks the refactors that remove them by impact, effort and risk. Run it with `/code-smells`.

Approving "Always allow" in Claude Code writes rules into `settings.json`, so review `git diff` before committing.

## macOS

On a new Mac, install the programs first with [Homebrew](https://brew.sh):

```sh
brew bundle --file ~/dotfiles/Brewfile
```

`Brewfile` lists command-line tools, apps and VS Code extensions. It is maintained by hand: add a line when you install something worth keeping. Entries for apps already installed outside Homebrew may fail.

Then link the macOS packages:

```sh
~/dotfiles/install.sh
```

**Ghostty** also reads `~/Library/Application Support/com.mitchellh.ghostty/config.ghostty`, and that file wins over `~/.config/ghostty/`. Empty or remove it after linking.

**Rex** keeps its font, theme and other settings in the app, not in `init.lua`. On a new Mac, run *Apply My Settings* and *Import My Theme* from its command palette; `init.lua` defines both. After editing `init.lua`, run `rex config reload`, and *Apply My Settings* again if you changed a setting.

**Karabiner-Elements** rewrites `karabiner.json` whenever you change something in its UI, so Stow must link the whole `~/.config/karabiner` directory, not the file. Move the existing directory away before running `install.sh`, then review `git diff` after changing settings in the app.

- `karabiner.json` is the active config: the `Josep · …` rules plus a per-device swap of `<` and `º` on the built-in Apple ISO keyboard. The PC Menu key is mapped to right Command, so tapping it alone opens Spotlight like the Windows key.
- `assets/complex_modifications/josep.json` holds the same rules, so they show up under *Add predefined rule* as **Josep** on a fresh install.
- Rules are evaluated in order; `Josep · Ctrl → Cmd` must stay last.

## Secret scanning

Two layers, both using [gitleaks](https://github.com/gitleaks/gitleaks):

- **Pre-commit hook** (`githooks/pre-commit`): scans staged changes and refuses the commit if a secret is found. Bypass a false positive with `git commit --no-verify`.
- **GitHub Action** (`.github/workflows/gitleaks.yml`): scans the full history on every push and pull request, so anything that slips past the hook still shows up. To bump gitleaks, update `VERSION` and `SHA256` together.

## License

[MIT](LICENSE)
