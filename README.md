# Dotfiles

Debian dotfiles for a keyboard-driven Sway desktop with Zsh, Neovim and Kitty.

## Stack

| Category | Tools |
|---|---|
| OS | Debian (also Arch, Fedora, openSUSE, Gentoo, Void via `install.sh`) |
| Window manager | Sway |
| Status bar | Waybar |
| Notifications | mako |
| On-screen indicators | wob (volume, mic, brightness) |
| Idle / lock | swayidle + swaylock |
| Display profiles | kanshi |
| Terminal | Kitty |
| Shell | Zsh + Oh My Zsh |
| Editor | Neovim + lazy.nvim |
| Terminal multiplexer | tmux |
| Launcher | Fuzzel |
| File manager | Yazi |
| PDF viewer | Zathura |
| Image viewer | imv |
| Browser | Firefox ESR |
| Media player | mpv |
| Music | mpd + rmpc (Mod+Shift+M), mpc, mpDris2 |
| Audio | PipeWire + WirePlumber + Wiremix |
| Network | NetworkManager + wlctl |
| Bluetooth | BlueZ + bluetui |
| Clipboard | wl-clipboard + cliphist |
| Brightness | brightnessctl |
| Theme | Muted Campbell (see Palette below) |

## What is tracked

The repository is a bare Git repository at `~/.cfg`, with `$HOME` as the work
tree. No symlinks are used; files are managed in place.

| Area | Paths |
|---|---|
| Shell | `.zshrc`, `.zprofile`, `.zshrc.local.example`, `.gitconfig` |
| Terminal | `.tmux.conf`, `.config/kitty/` |
| Window manager | `.config/sway/`, `.config/waybar/`, `.config/kanshi/`, `.config/swaylock/`, `.config/wob/`, `.config/greetd/sway-login` |
| Desktop | `.config/mako/`, `.config/fuzzel/`, `.config/fontconfig/`, `.config/mimeapps.list`, `.config/user-dirs.dirs`, `.local/share/applications/` |
| GTK | `.gtkrc-2.0`, `.config/gtk-3.0/`, `.config/gtk-4.0/` |
| Editor | `.config/nvim/` |
| CLI tools | `.config/atuin/`, `.config/btop/`, `.config/tealdeer/`, `.config/yazi/`, `.config/rtk/`, `.config/gh/config.yml`, `.config/opencode/`, `.config/aria2/aria2.conf.example` |
| Audio and music | `.config/mpd/`, `.config/rmpc/`, `.config/wiremix/`, `.config/wireplumber/` |
| Documents | `.config/pandoc/`, `.config/zathura/` |
| Services | `.config/systemd/user/`, `.config/NetworkManager/dispatcher.d/90-netpref` |
| Scripts | `.local/bin/` (tracked ones only), `.local/share/dota-accept/` |
| Claude Code | `.claude/` (see [Claude Code](#claude-code)) |
| Setup | `install.sh`, `packages/` (`packages.txt`: every distro), `README.md` |

## Palette

Campbell-style: true neutral grays plus three accents that are far apart in hue,
so nothing is hard to tell apart. No blue or purple in the UI.

| Role | Color |
|---|---|
| Background | `#0C0C0C` |
| Panel | `#161616` |
| Selection | `#333333` |
| Border | `#2A2A2A` |
| Focus border | `#707070` |
| Dim text / icons | `#6B6B6B` |
| Text | `#B8B8B8` |
| Strong text | `#D4D4D4` |
| **Red**: error, urgent, muted | `#CC5F5A` |
| **Green**: success | `#7BAA62` |
| **Amber**: warning, highlights, links | `#D1A34D` |

Each accent always means the same thing in every app. nvim syntax uses only
four colors: red keywords, green strings, amber functions, strong-gray types
and numbers. Blue, purple and cyan exist only as quiet terminal slots in
`.config/kitty/themes/campbell.conf` for programs like `ls`; the UI never uses them.

Used by kitty, nvim, Sway, Waybar, mako, fuzzel, wob, swaylock, GTK, tmux, btop,
fzf, atuin and zathura. The values are repeated by hand in each config.

GTK uses Adwaita-dark recolored by `.config/gtk-3.0/gtk.css` and
`.config/gtk-4.0/gtk.css`, with Papirus-Dark icons and the Adwaita cursor.
`.config/sway/scripts/gtk-theme` sets the matching gsettings at login.

## Sway shortcuts

`Mod` = Super / Windows key.

| Shortcut | Action |
|---|---|
| `Mod + Enter` | Open terminal |
| `Mod + D` | Application launcher |
| `Mod + W` | Open Firefox |
| `Mod + E` | Open Yazi |
| `Mod + T` | Open Telegram |
| `Mod + X` | Run a command |
| `Mod + Shift + O` | Display mode menu (kanshi profiles) |
| `Mod + Shift + V` | Show or hide v2rayN (proxy) |
| `Mod + Shift + M` | Show or hide music (rmpc) |
| `Mod + Ctrl + B` | Toggle Waybar |
| `Mod + Space` | Switch keyboard layout (us / ir) |
| `Mod + /` | Help menu |
| `Mod + C` | Clipboard history |
| `Mod + Print` | Screenshot a region to clipboard |
| `Mod + Shift + Print` / `Mod + Ctrl + Print` | Screenshot screen / region to `~/Pictures/screenshots` |
| `Mod + Shift + Q` | Close window |
| `Mod + Shift + C` | Reload configuration |
| `Mod + Shift + E` | Exit Sway |
| `Mod + H/J/K/L` | Focus window |
| `Mod + Shift + H/J/K/L` | Move window |
| `Mod + Ctrl + H/J/K/L` | Resize window |
| `Mod + 1–9` | Switch workspace |
| `Mod + Shift + 1–9` | Move window to workspace |
| `Mod + Ctrl + 1–9` | Peek: float workspace N's window over this one (toggle) |
| `Mod + Ctrl + =` / `-` | Peek window more / less opaque |
| `Mod + B` | Split vertically |
| `Mod + V` | Split horizontally |
| `Mod + F` | Toggle fullscreen |
| `Mod + Shift + Space` | Toggle floating |
| `Mod + Esc` | Lock screen |
| `Mod + Shift + N` | Network manager (wlctl) |
| `Mod + Shift + B` | Bluetooth manager (bluetui) |
| `Mod + Shift + A` | Audio mixer (wiremix) |
| `Mod + Shift + P` | Power menu |

### Hardware controls

Volume, mic and brightness changes show a gray bar on screen (wob), red when
muted. Waybar also shows volume, mic state, brightness and keyboard layout.

| Shortcut | Action |
|---|---|
| `Mod + F1` | Toggle audio mute |
| `Mod + F2` / `F3` | Volume down / up |
| `Mod + F4` | Toggle microphone mute |
| `Mod + F5` / `F6` | Brightness down / up |
| `Mod + F7` / `F8` / `F9` | Music previous / play-pause / next |
| `Mod + F10` | Shuffle the rest of the queue |

The network, Bluetooth, and audio tools run in floating Kitty windows.

## tmux shortcuts

Prefix: `Ctrl + Space`

| Shortcut | Action |
|---|---|
| `Prefix + [` | Enter copy mode |
| `v` | Begin selection |
| `y` | Copy selection to system clipboard |
| `Prefix + r` | Reload tmux configuration |
| `Alt + H/J/K/L` | Navigate panes |
| `Alt + Shift + H/J/K/L` | Resize panes |

Mouse support and Vim-style copy mode are enabled. Plugins are managed by TPM.

## Kitty

| Shortcut | Action |
|---|---|
| `Ctrl + Shift + H` | Open terminal scrollback in Neovim |

## Quick setup

Works on Debian/Ubuntu, Arch, Fedora, openSUSE, Gentoo and Void, and on distros
based on them (Mint, Pop!_OS, Artix, Manjaro, EndeavourOS, Nobara and so on), with
systemd, OpenRC or runit.

1. Install git and curl, and get `sudo` for your user:

   | Distro | Command |
   |---|---|
   | Debian / Ubuntu | `sudo apt-get install git curl ca-certificates` |
   | Arch | `sudo pacman -S git curl` |
   | Fedora | `sudo dnf install git curl` |
   | openSUSE | `sudo zypper install git curl` |
   | Gentoo | `sudo emerge dev-vcs/git net-misc/curl` |
   | Void | `sudo xbps-install git curl` |

2. Download the installer:

   ```sh
   curl -fsSL https://raw.githubusercontent.com/f0x1en/dotfiles/main/install.sh -o /tmp/dotfiles-install.sh
   ```

3. Run it. Pick one:

   ```sh
   sh /tmp/dotfiles-install.sh            # full Sway desktop
   sh /tmp/dotfiles-install.sh --cli      # shell, nvim, tmux, yazi only: servers, VMs without graphics
   sh /tmp/dotfiles-install.sh --dry-run  # print the packages for this distro, install nothing
   ```

Run it as your normal user, not as root: as root it would configure `/root`.
It is safe to re-run. Conflicting files are backed up to
`~/.dotfiles-backup-TIMESTAMP` before checkout.

If GitHub hangs, start the proxy on `127.0.0.1:10808` and add
`-x http://127.0.0.1:10808` to the `curl` line. The installer then uses that
proxy by itself when it answers. Use another proxy with
`DOTFILES_PROXY=http://host:port sh ...`, or turn it off with `DOTFILES_PROXY=none`.

### Per distro

- Packages come from `packages/packages.txt`: Debian names, plus the Arch,
  Fedora, openSUSE, Gentoo and Void name where it differs. A name the distro does
  not have is skipped with a warning, and the run goes on. Fix a wrong name there.
- Tools missing from the main repos come from the distro's extra repos, enabled
  by the installer: the AUR on Arch (built with `makepkg`, as your user), the
  GURU overlay on Gentoo, COPR on Fedora (`yazi`, `scrcpy`).
- Still not packaged anywhere on that distro, so skipped: `wlrctl` and `mpdris2`
  on Gentoo; `tealdeer` on Fedora; a few fonts and OCR languages. `yazi` also
  comes from its GitHub release when no package exists.
- Debian 13 (trixie): `cargo` is 1.85, so `wiremix` gets a newer Rust through rustup.
- Gentoo builds from source: the desktop set takes hours. Try `--cli` first.
- Init systems: system services (NetworkManager, bluetooth, and seatd where
  there is no logind) are enabled for systemd, OpenRC or runit. Without systemd,
  Sway starts ssh-agent, PipeWire, mpd and music-watch itself
  (`.config/sway/scripts/session-services`), and `.zprofile` makes
  `XDG_RUNTIME_DIR` when nothing else does.
- Another distro: add a column for it in `packages/packages.txt` and a case for
  its package manager in `install.sh` (four one-line functions).

### VMs and fresh installs

- A minimal install (no desktop) gets the whole Sway stack and `greetd`, which
  then owns the login screen. For the tuigreet login used here, set
  `command = "tuigreet --time --remember --remember-session --asterisks --sessions /usr/share/wayland-sessions --session-wrapper /usr/local/bin/sway-login"`
  in `/etc/greetd/config.toml`. `sway-login` runs the session through `zsh -l`
  so `~/.zprofile` sets PATH; a copy is in `.config/greetd/sway-login`
  (neither /etc file is tracked).
- No `sudo` yet: `su -`, install `sudo`, add your user to the `sudo` group
  (Debian) or `wheel` group (the others), then log in again.
- VMware: enable 3D acceleration, or start Sway with `WLR_RENDERER=pixman`; add
  `open-vm-tools` for clipboard and resize. VirtualBox: use VMSVGA with 3D on.
- No graphics at all: use `--cli`.

### What the installer does

1. Clones `f0x1en/dotfiles` as a bare repository at `~/.cfg`.
2. Installs `packages/packages.txt` with the distro's package manager
   (`--cli`: only the `[cli]` section).
3. Backs up conflicting files, then checks out the repository into `$HOME`.
4. Sets Zsh as the login shell.
5. Installs Oh My Zsh, TPM with the tmux plugins, and the Neovim plugins.
6. Creates `~/.config/aria2/aria2.conf` with a random RPC secret.
7. Desktop only: installs JetBrainsMono Nerd Font into `~/.local/share/fonts`,
   `bluetui`, `wlctl` and `rmpc` from GitHub release binaries, and `wiremix`
   with Cargo (rustup when the system Rust is older than 1.88). Enables the
   user mpd services.
8. Desktop only: enables NetworkManager, bluetooth and (no logind) seatd.
   Enables the user `ssh-agent.socket` (systemd). Copy your SSH key to `~/.ssh` yourself;
   Sway asks for its passphrase at login (`ssh-add` with zenity).
9. Installs the Claude killswitch from `packages/claude-killswitch.*` into
   `/etc` (nftables rule for your uid, systemd service). It rejects direct
   traffic to Anthropic, so `claude` only works through the proxy at
   `127.0.0.1:10808` (the `claude()` function in `.zshrc`). Start that proxy
   first, or remove the rule: `sudo systemctl disable --now claude-killswitch`.
   OpenRC and Artix runit: `/etc/local.d/claude-killswitch.start`; Void: a line in `/etc/rc.local`.

Failed or skipped steps are listed again at the end of the run. The installer
does not remove packages or configure API keys or credentials.

## Manual setup and optional tools

Some tools used by the configuration are not packaged in Debian:

```sh
# Rust-based Wayland tools used by Sway keybindings
cargo install wiremix bluetui wlctl

# Optional personal tools referenced by shell helpers and configs
# uv, opencode, reels, omniroute, hermes
```

Other manual steps:

- Install Oh My Zsh if you did not use the installer:
  `git clone --depth=1 https://github.com/ohmyzsh/ohmyzsh.git ~/.oh-my-zsh`
- Install TPM:
  `git clone --depth=1 https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm`
  then press `Prefix + I` inside tmux.
- Run `nvim` once and use `:Lazy sync` if plugins were not installed.
- Log out and select Sway at the login screen.

## Claude Code

Tracked: `.claude/CLAUDE.md`, `.claude/settings.json`, `.claude/statusline.sh`,
`.claude/hooks/`, `.claude/skills/{park,where-am-i,pdf-md}`, `.config/rtk/config.toml`.
Credentials, history, projects and handoff notes are never tracked (`.gitignore`
ignores every file that is not already tracked). Third-party skills: see
`.claude/skills/THIRD-PARTY.md`.

| Piece | What it does |
|---|---|
| Concise output style | Lead with the result, no preamble or recaps (`outputStyle` in settings) |
| Default modes | `session-start.sh` and `caveman-reminder.sh` turn on caveman, i-have-adhd and ponytail each session |
| `/park` | Save a handoff note to `~/.claude/handoffs/` (goal, done, state, one next step) |
| `/where-am-i` | Read it back: seven fixed lines ending in one next step |
| Status line | model, directory, git branch and changes, context %, `handoff` flag |
| Notifications | Desktop alert when Claude needs you; "finished" alert only for turns over 30 s |
| Guard hook | Blocks `git add -A` / `add .` / `add -f <dir>` on the dotfiles repo; asks before force-push, `reset --hard`, `clean -f` |
| rtk hook | Condenses `git status`, `ls`, build output; `cat`, `head`, `tail`, `sed`, `git diff/show` stay exact |

## Secrets and local overrides

These files are intentionally not tracked:

| Path | Purpose |
|---|---|
| `.zshrc.local` | API keys and machine-specific shell overrides |
| `.config/gh/hosts.yml` | GitHub CLI credentials |
| `.config/aria2/aria2.conf` | aria2 RPC secret |
| `.config/opencode/auth.json` | OpenCode credentials |

`.gitignore` is one line, `*`: git ignores every file in `$HOME` that is not
already tracked. Keys, password stores, browser profiles and history can only
enter the repo through a deliberate `config add -f <file>`.

Start with the example file:

```sh
cp ~/.zshrc.local.example ~/.zshrc.local
$EDITOR ~/.zshrc.local
```

`~/.zshrc` sources `~/.zshrc.local` at the end if it exists.

## Dotfiles workflow

Managed using a bare Git repository and the `config` alias defined in `.zshrc`.

```sh
config status
config add -u <tracked-file>   # -u: never adds a new file
config add -f <new-file>    # once, to start tracking it
config diff --cached
config commit -m "feat: describe change"
config push
```

Because `$HOME` is the work tree, never use `config add -A`. Add explicit paths
only. Use `config add -u` for tracked files: plain `add` on a file inside a
directory warns "paths are ignored" and exits 1, because `.gitignore` is `*`.
New files need `config add -f <file>` once.
Never `-f` a directory: check `config diff --cached --stat` before each commit.

If untracked files are noisy, they are hidden with:

```sh
config config status.showUntrackedFiles no
```

For Bash or a non-interactive shell, use the full command:

```sh
git --git-dir="$HOME/.cfg" --work-tree="$HOME" status
```

## Notes

- `.gitconfig` uses `gh` as the credential helper. If you need a proxy for
  GitHub, add an `[http]` `proxy` entry yourself; none is configured.
- Yazi uses Kitty's graphics protocol for image previews.
- GTK, cursor, and icon theme names must be installed separately if you want the
  exact desktop appearance.
- `.config/NetworkManager/dispatcher.d/90-netpref` is not active by itself:
  NetworkManager only reads `/etc/NetworkManager/dispatcher.d/`. It also
  hardcodes the interface names `wlp0s20f3` and `enp2s0`, as does
  `.local/bin/netpref`. Edit both before using them on another machine.
- Not installed by the installer: Claude Code itself, and the `caveman`,
  `ponytail` and other third-party skills named in `.claude/CLAUDE.md`
  (see `.claude/skills/THIRD-PARTY.md`).
