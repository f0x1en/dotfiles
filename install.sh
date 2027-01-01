#!/bin/sh
set -eu

# Usage: install.sh [--cli] [--dry-run]
#   --cli      shell and terminal tools only (servers, VMs without graphics)
#   --dry-run  print the packages for this distro, install nothing
PROFILE=desktop
DRY_RUN=0
for arg in "$@"; do
    case "$arg" in
        --cli) PROFILE=cli ;;
        --dry-run) DRY_RUN=1 ;;
        *) printf 'error: unknown option: %s\n' "$arg" >&2; exit 1 ;;
    esac
done
# Dry run: only the package list goes to stdout (fd 3), all progress to stderr.
[ "$DRY_RUN" -eq 1 ] && exec 3>&1 1>&2

REPO_URL="${DOTFILES_REPO_URL:-https://github.com/f0x1en/dotfiles.git}"
CFG="${DOTFILES_GIT_DIR:-$HOME/.cfg}"
WORK_TREE="${DOTFILES_WORK_TREE:-$HOME}"

say() { printf '%s\n' "$*"; }
# Use the local proxy for every download (git, curl, cargo, rustup) when it answers.
# Override with DOTFILES_PROXY=http://host:port, or DOTFILES_PROXY=none to disable.
PROXY="${DOTFILES_PROXY:-http://127.0.0.1:10808}"
if [ "$PROXY" != none ] && command -v curl >/dev/null 2>&1 &&
    curl -sI --connect-timeout 3 -m 10 -x "$PROXY" -o /dev/null https://github.com 2>/dev/null; then
    export http_proxy="$PROXY" https_proxy="$PROXY" HTTP_PROXY="$PROXY" HTTPS_PROXY="$PROXY"
    export no_proxy=localhost,127.0.0.1,::1 NO_PROXY=localhost,127.0.0.1,::1
    printf 'Using proxy %s\n' "$PROXY"
    # sudo drops the proxy variables, so hand the proxy to apt explicitly.
    APT_OPTS="-o Acquire::http::Proxy=$PROXY -o Acquire::https::Proxy=$PROXY"
elif [ "$PROXY" != none ]; then
    printf 'No proxy at %s; downloading directly.\n' "$PROXY" >&2
fi
APT_OPTS="${APT_OPTS:-}"

# Fail fast instead of hanging on a dead connection.
curl() { command curl --connect-timeout 20 "$@"; }

warnings=""
warn() {
    printf 'warning: %s\n' "$*" >&2
    warnings="$warnings
- $*"
}

# Run a command up to three times (GitHub downloads fail now and then).
retry() {
    n=1
    while ! "$@"; do
        [ "$n" -ge 3 ] && return 1
        n=$((n + 1))
        sleep 3
    done
}
die() { printf 'error: %s\n' "$*" >&2; exit 1; }

if [ ! -r /etc/os-release ]; then
    die "Cannot identify the operating system."
fi

. /etc/os-release

# Distro family picks the package manager and the name column in packages.txt.
case " ${ID:-} ${ID_LIKE:-} " in
    *" debian "*|*" ubuntu "*) FAMILY=debian ;;
    *" arch "*|*" artix "*) FAMILY=arch ;;
    *" fedora "*|*" rhel "*) FAMILY=fedora ;;
    *" suse "*|*" opensuse "*|*" opensuse-tumbleweed "*) FAMILY=suse ;;
    *" void "*) FAMILY=void ;;
    *) die "Unsupported distro '${ID:-unknown}'. Supported: Debian/Ubuntu, Arch, Fedora, openSUSE, Void and their derivatives. Add a column for it in packages/packages.txt." ;;
esac

if [ "$(id -u)" -eq 0 ]; then
    as_root() { "$@"; }
else
    if ! command -v sudo >/dev/null 2>&1; then
        die "Install sudo or run this script as root."
    fi
    # Pass the proxy on: sudo drops these variables. Empty means no proxy.
    as_root() {
        sudo env http_proxy="${http_proxy:-}" https_proxy="${https_proxy:-}" \
            HTTP_PROXY="${HTTP_PROXY:-}" HTTPS_PROXY="${HTTPS_PROXY:-}" \
            no_proxy="${no_proxy:-}" NO_PROXY="${NO_PROXY:-}" "$@"
    }
fi

case "$FAMILY" in
    debian)
        pkg_refresh() { as_root env DEBIAN_FRONTEND=noninteractive apt-get $APT_OPTS update; }
        pkg_known() { apt-cache show "$1" >/dev/null 2>&1; }
        pkg_install() { as_root env DEBIAN_FRONTEND=noninteractive apt-get $APT_OPTS install -y --no-install-recommends "$@"; }
        ;;
    arch)
        pkg_refresh() { as_root pacman -Sy --noconfirm; }
        pkg_known() { pacman -Si "$1" >/dev/null 2>&1; }
        # -u too: installing after -Sy without upgrading leaves a partial upgrade.
        pkg_install() { as_root pacman -Su --needed --noconfirm "$@"; }
        ;;
    fedora)
        pkg_refresh() { as_root dnf -q makecache; }
        pkg_known() { dnf -q repoquery --available "$1" 2>/dev/null | grep -q .; }
        pkg_install() { as_root dnf install -y "$@"; }
        ;;
    suse)
        pkg_refresh() { as_root zypper --non-interactive refresh; }
        # -C: zypper matches names case-insensitively, but install wants the exact case.
        pkg_known() { zypper -q search -x -C "$1" >/dev/null 2>&1; }
        pkg_install() { as_root zypper --non-interactive install --no-recommends "$@"; }
        ;;
    void)
        pkg_refresh() { as_root xbps-install -Sy; }
        pkg_known() { xbps-query -R "$1" >/dev/null 2>&1; }
        pkg_install() { as_root xbps-install -uy "$@"; }
        ;;
esac

if ! command -v git >/dev/null 2>&1; then
    [ "$DRY_RUN" -eq 0 ] || die "--dry-run needs git. Install it first."
    say "Installing git..."
    pkg_refresh || warn "Could not refresh the package index."
    pkg_install git || die "Could not install git."
fi

# Extra repos a package line can ask for (see the header of packages.txt).
enable_extra_repos() {
    if grep -q '^copr:' "$1"; then
        as_root dnf install -y dnf-command\(copr\) >/dev/null 2>&1 || true
        for project in $(sed -n 's/^copr:\([^:]*\):.*/\1/p' "$1" | sort -u); do
            as_root dnf copr enable -y "$project" || warn "Could not enable COPR $project."
        done
    fi
}

if [ ! -d "$CFG" ]; then
    say "Cloning dotfiles into $CFG..."
    git clone --bare "$REPO_URL" "$CFG"
elif [ "$DRY_RUN" -eq 0 ]; then
    # Fast-forward only: a clone with unpushed commits is left as it is.
    say "Updating the existing clone in $CFG..."
    branch=$(git --git-dir="$CFG" rev-parse --abbrev-ref HEAD 2>/dev/null || printf main)
    retry git --git-dir="$CFG" fetch "$REPO_URL" "$branch:$branch" ||
        warn "Could not update $CFG (offline or unpushed commits); using it as it is."
fi

if ! git --git-dir="$CFG" rev-parse --verify HEAD >/dev/null 2>&1; then
    die "Cannot read the dotfiles repository at $CFG"
fi

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT HUP INT TERM

git --git-dir="$CFG" show HEAD:packages/packages.txt >"$tmp/packages.txt" ||
    die "packages/packages.txt is missing from $CFG. It is an old clone: move it away and run again."
git --git-dir="$CFG" ls-tree -r --name-only HEAD >"$tmp/tracked.txt"

# Print this distro's package names, one per line (see the header of packages.txt).
resolve_packages() {
    section=cli
    while IFS= read -r line || [ -n "$line" ]; do
        case "$line" in
            ''|\#*) continue ;;
            '[cli]') section=cli; continue ;;
            '[desktop]') section=desktop; continue ;;
        esac
        [ "$section" = desktop ] && [ "$PROFILE" = cli ] && continue
        set -- $line
        name=$1
        shift
        for field in "$@"; do
            case "$field" in "$FAMILY="*) name=${field#*=} ;; esac
        done
        [ "$name" = - ] && continue
        printf '%s\n' "$name" | tr , '\n'
    done
}
resolve_packages <"$tmp/packages.txt" >"$tmp/wanted.txt"
# Artix keeps the service files in separate packages, one per init system.
if [ "$PROFILE" = desktop ] && [ "${ID:-}" = artix ]; then
    if [ -d /etc/runit/sv ]; then init=runit
    elif command -v rc-update >/dev/null 2>&1; then init=openrc
    else die "Artix: only runit and OpenRC are supported."
    fi
    printf "%s-$init\n" dbus elogind networkmanager bluez >>"$tmp/wanted.txt"
fi
[ -s "$tmp/wanted.txt" ] || die "The package manifest is empty."

say "Installing $FAMILY packages ($PROFILE profile)..."
[ "$DRY_RUN" -eq 1 ] || enable_extra_repos "$tmp/wanted.txt"
pkg_refresh || warn "Could not refresh the package index."

# AUR packages are built after the rest (they need base-devel and git).
grep '^aur:' "$tmp/wanted.txt" | sed 's/^aur://' >"$tmp/aur.txt" || true
grep -v '^aur:' "$tmp/wanted.txt" >"$tmp/repo.txt" || true

# Skip names this distro does not know: one unknown name aborts the whole install.
set --
while IFS= read -r package; do
    if pkg_known "${package#copr:*:}"; then
        set -- "$@" "$package"
    else
        warn "package not available, skipping: $package"
    fi
done <"$tmp/repo.txt"

if [ "$DRY_RUN" -eq 1 ]; then
    { printf '%s\n' "$@"; sed 's/^/aur:/' "$tmp/aur.txt"; } >&3
    [ -n "$warnings" ] && printf '\nSkipped:%s\n' "$warnings" >&2
    exit 0
fi

# Strip the repo marker: dnf wants the bare name.
set -- $(printf '%s\n' "$@" | sed 's/^copr:[^:]*://')
pkg_install "$@" || die "Package installation failed."

install_aur() {
    [ -s "$tmp/aur.txt" ] || return 0
    if [ "$(id -u)" -eq 0 ]; then
        warn "AUR packages need a normal user (makepkg refuses root): $(tr '\n' ' ' <"$tmp/aur.txt")"
        return 0
    fi
    while IFS= read -r package; do
        pacman -Q "$package" >/dev/null 2>&1 && continue
        say "Building $package from the AUR..."
        rm -rf "$tmp/aur-$package"
        retry git clone --depth=1 "https://aur.archlinux.org/$package.git" "$tmp/aur-$package" &&
            (cd "$tmp/aur-$package" && makepkg -si --noconfirm --needed) ||
            warn "Could not build $package from the AUR."
    done <"$tmp/aur.txt"
}
install_aur

backup="$HOME/.dotfiles-backup-$(date +%Y%m%d-%H%M%S)"
backed_up=0

backup_path() {
    src=$1
    rel=${src#"$HOME"/}
    dest="$backup/$rel"
    mkdir -p "$(dirname "$dest")"
    mv "$src" "$dest"
    backed_up=1
}

say "Checking for conflicting configuration files..."
while IFS= read -r path; do
    [ -n "$path" ] || continue

    parent=$(dirname "$path")
    while [ "$parent" != "." ]; do
        target="$HOME/$parent"
        if [ -L "$target" ] || { [ -e "$target" ] && [ ! -d "$target" ]; }; then
            say "Backing up $target"
            backup_path "$target"
            mkdir -p "$target"
        fi
        parent=$(dirname "$parent")
    done

    target="$HOME/$path"
    if [ -L "$target" ] && [ "$(readlink "$target")" = "$(git --git-dir="$CFG" show "HEAD:$path")" ]; then
        continue  # tracked symlink, already right
    elif [ -L "$target" ] || [ -d "$target" ]; then
        say "Backing up $target"
        backup_path "$target"
    elif [ -e "$target" ]; then
        git --git-dir="$CFG" show "HEAD:$path" >"$tmp/expected"
        if ! cmp -s "$tmp/expected" "$target"; then
            say "Backing up $target"
            backup_path "$target"
        fi
    fi
done <"$tmp/tracked.txt"

branch=$(git --git-dir="$CFG" rev-parse --abbrev-ref HEAD 2>/dev/null || printf 'main')

say "Checking out dotfiles ($branch) into $WORK_TREE..."
git --git-dir="$CFG" --work-tree="$WORK_TREE" checkout -f "$branch"
git --git-dir="$CFG" --work-tree="$WORK_TREE" config status.showUntrackedFiles no

install_shell() {
    zsh_path=$(command -v zsh || true)
    [ -n "$zsh_path" ] || return 0

    login_shell=$(getent passwd "$(id -un)" | cut -d: -f7)
    if [ "$login_shell" != "$zsh_path" ]; then
        say "Setting zsh as the login shell..."
        as_root usermod -s "$zsh_path" "$(id -un)" ||
            warn "Could not change the login shell. Run: sudo usermod -s $zsh_path $(id -un)"
    fi
}

install_omz() {
    [ -f "$HOME/.oh-my-zsh/oh-my-zsh.sh" ] && return 0
    say "Installing Oh My Zsh..."
    rm -rf "$HOME/.oh-my-zsh"
    retry git clone --depth=1 https://github.com/ohmyzsh/ohmyzsh.git "$HOME/.oh-my-zsh" ||
        warn "Could not install Oh My Zsh. Run: git clone --depth=1 https://github.com/ohmyzsh/ohmyzsh.git ~/.oh-my-zsh"
}

install_tpm() {
    if [ ! -d "$HOME/.tmux/plugins/tpm" ]; then
        say "Installing tmux plugin manager..."
        retry git clone --depth=1 https://github.com/tmux-plugins/tpm \
            "$HOME/.tmux/plugins/tpm" || {
            warn "Could not install tmux plugin manager."
            return 0
        }
    fi

    command -v tmux >/dev/null 2>&1 || return 0

    say "Installing tmux plugins..."
    timeout 120 "$HOME/.tmux/plugins/tpm/bin/install_plugins" >/dev/null 2>&1 ||
        warn "tmux plugin installation failed. Open tmux and press prefix + I."
}

install_fonts() {
    font_dir="$HOME/.local/share/fonts"
    mkdir -p "$font_dir"

    if [ ! -f "$font_dir/JetBrainsMonoNerdFont-Regular.ttf" ]; then
        say "Installing JetBrainsMono Nerd Font..."
        archive="$tmp/JetBrainsMono.zip"
        if retry curl -fSL --progress-bar \
            "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip" \
            -o "$archive"; then
            unzip -oq "$archive" -d "$font_dir" ||
                warn "Could not extract the JetBrainsMono Nerd Font archive."
        else
            warn "Could not download JetBrainsMono Nerd Font."
        fi
    fi

    if command -v fc-cache >/dev/null 2>&1; then
        fc-cache -f "$font_dir" >/dev/null 2>&1 || true
    fi
}

install_aria2_config() {
    conf="$HOME/.config/aria2/aria2.conf"
    example="$HOME/.config/aria2/aria2.conf.example"

    [ -f "$conf" ] && return 0
    [ -f "$example" ] || return 0

    say "Creating aria2 configuration..."
    secret=$(od -An -N24 -tx1 /dev/urandom | tr -d ' \n')
    sed -e "s|__HOME__|$HOME|g" \
        -e "s|__RPC_SECRET__|$secret|g" "$example" >"$conf"
    chmod 600 "$conf"
}

install_neovim_plugins() {
    command -v nvim >/dev/null 2>&1 || return 0

    say "Installing Neovim plugins..."
    timeout 300 nvim --headless "+Lazy! sync" +qa >/dev/null 2>&1 ||
        warn "Neovim plugin installation failed. Run :Lazy sync inside nvim."
}

install_release_bin() {
    # install_release_bin NAME URL: static musl binary into ~/.local/bin
    command -v "$1" >/dev/null 2>&1 && return 0
    say "Installing $1 from the GitHub release..."
    mkdir -p "$HOME/.local/bin"
    if retry curl -fSL --progress-bar "$2" -o "$tmp/$1.bin"; then
        install -m 755 "$tmp/$1.bin" "$HOME/.local/bin/$1"
    else
        warn "Could not install $1 (Mod+Shift+B/N need bluetui/wlctl)."
    fi
}

install_tui_tools() {
    case "$(uname -m)" in
        x86_64) arch=x86_64 ;;
        aarch64) arch=aarch64 ;;
        *) arch="" ;;
    esac
    if [ -n "$arch" ]; then
        install_release_bin bluetui \
            "https://github.com/pythops/bluetui/releases/latest/download/bluetui-$arch-linux-musl"
        install_release_bin wlctl \
            "https://github.com/aashish-thapa/wlctl/releases/latest/download/wlctl-$arch-unknown-linux-musl"
        install_rmpc
    fi
}

install_rmpc() {
    # rmpc (mpd TUI on Mod+Shift+M): pinned release tarball, checked against its sha256.
    command -v rmpc >/dev/null 2>&1 && return 0
    case "$arch" in
        x86_64) sum=b03d4b777cf0afe61107abb4ee847b7c6539b8f5c76555fd759cd15a6c1ff604 ;;
        aarch64) sum=12d9bb3bcabfe90c0573afac9b11e20333262872966a8769967611b578ff7328 ;;
    esac
    say "Installing rmpc from the GitHub release..."
    mkdir -p "$HOME/.local/bin" "$tmp/rmpc"
    if retry curl -fSL --progress-bar -o "$tmp/rmpc.tgz" \
            "https://github.com/mierak/rmpc/releases/download/v0.11.0/rmpc-v0.11.0-$arch-unknown-linux-gnu.tar.gz" &&
        echo "$sum  $tmp/rmpc.tgz" | sha256sum -c --quiet - &&
        tar xzf "$tmp/rmpc.tgz" -C "$tmp/rmpc"; then
        install -m 755 "$tmp/rmpc/rmpc" "$HOME/.local/bin/rmpc"
    else
        warn "Could not install rmpc (Mod+Shift+M music player)."
    fi
}

install_uv() {
    # Runs pdf-fixmap (called by pdfmd). Not packaged in Debian.
    command -v uv >/dev/null 2>&1 && return 0
    case "$(uname -m)" in x86_64|aarch64) ;; *) return 0 ;; esac
    say "Installing uv from the GitHub release..."
    mkdir -p "$HOME/.local/bin" "$tmp/uv"
    if retry curl -fSL --progress-bar -o "$tmp/uv.tgz" \
            "https://github.com/astral-sh/uv/releases/latest/download/uv-$(uname -m)-unknown-linux-musl.tar.gz" &&
        tar xzf "$tmp/uv.tgz" -C "$tmp/uv"; then
        install -m 755 "$tmp"/uv/*/uv "$tmp"/uv/*/uvx "$HOME/.local/bin/"
    else
        warn "Could not install uv (pdfmd glyph repair)."
    fi
}

install_v2rayn() {
    # Proxy GUI (Mod+Shift+V), started by Sway. In no distro repo: pinned .deb, checked against its sha256.
    [ -x /usr/bin/v2rayn ] && return 0
    case "$FAMILY-$(uname -m)" in
        debian-x86_64) deb=64 sum=b7220c636d17b925814804d4171cba9b3aa1f771baae8b570403f2c8850406e8 ;;
        debian-aarch64) deb=arm64 sum=153daec572fb91a1e59521c569c5c442997046df02abaf8f44b75d0247548f95 ;;
        *) warn "v2rayN (Mod+Shift+V) is only installed on Debian/Ubuntu. Get it from https://github.com/2dust/v2rayN/releases"; return 0 ;;
    esac
    say "Installing v2rayN from the GitHub release (~85 MB)..."
    retry curl -fSL --progress-bar -o "$tmp/v2rayn.deb" \
        "https://github.com/2dust/v2rayN/releases/download/7.25.6/v2rayN-linux-$deb.deb" &&
        echo "$sum  $tmp/v2rayn.deb" | sha256sum -c --quiet - &&
        pkg_install "$tmp/v2rayn.deb" ||
        warn "Could not install v2rayN (Mod+Shift+V)."
}

install_wiremix() {
    # No release binary and no Debian package. Needs Rust >= 1.88; Debian 13 has 1.85,
    # so use rustup when the system cargo is older.
    command -v wiremix >/dev/null 2>&1 && return 0
    export PATH="$HOME/.cargo/bin:$PATH"
    need="1.88"
    have=$(cargo --version 2>/dev/null | sed -n 's/^cargo \([0-9]*\.[0-9]*\).*/\1/p')
    if [ -z "$have" ] || [ "$(printf '%s\n%s\n' "$need" "$have" | sort -V | head -n1)" != "$need" ]; then
        say "Installing a newer Rust toolchain with rustup..."
        if retry curl -fsSL https://sh.rustup.rs -o "$tmp/rustup.sh"; then
            sh "$tmp/rustup.sh" -y --profile minimal --no-modify-path ||
                { warn "Could not install rustup; wiremix (Mod+Shift+A) not installed."; return 0; }
        else
            warn "Could not download rustup; wiremix (Mod+Shift+A) not installed."
            return 0
        fi
    fi
    say "Installing wiremix via cargo..."
    cargo install --locked wiremix || warn "Could not install wiremix (Mod+Shift+A)."
}

install_rtk() {
    # Command-output compressor used by the Claude Code PreToolUse hook in
    # ~/.claude/settings.json. The hook is a silent no-op when rtk is missing.
    # Apache-2.0 hook-only build, pinned. Do NOT `cargo install rtk` from crates.io:
    # that is a different, unrelated package.
    command -v cargo >/dev/null 2>&1 || return 0
    command -v rtk >/dev/null 2>&1 && return 0
    say "Installing rtk (Apache-2.0 hook build, ~5 min)..."
    cargo install --git https://github.com/rtk-ai/rtk --tag v1.1.0 --no-default-features rtk ||
        warn "Could not install rtk (optional)."
}

install_claude_tools() {
    # Claude Code (native build) and apb, which the PostToolUseFailure hook in
    # ~/.claude/settings.json calls. Skills, hooks and settings come from this repo.
    # Anthropic traffic goes only through the local proxy (the killswitch blocks direct).
    if ! command -v claude >/dev/null 2>&1; then
        say "Installing Claude Code through the proxy 127.0.0.1:10808..."
        # Not curl | bash: that hides a failed download.
        curl -fsSL -x http://127.0.0.1:10808 https://claude.ai/install.sh -o "$tmp/claude.sh" &&
            HTTPS_PROXY=http://127.0.0.1:10808 HTTP_PROXY=http://127.0.0.1:10808 bash "$tmp/claude.sh" ||
            warn "Could not install Claude Code (is the proxy on 127.0.0.1:10808 up?)."
    fi
    command -v npm >/dev/null 2>&1 || { warn "npm missing; skipped apb (Claude failure hook)."; return 0; }
    [ -x "$HOME/.local/lib/npm/bin/apb" ] && return 0
    say "Installing apb (agent-playbook CLI)..."
    npm install -g --ignore-scripts --prefix "$HOME/.local/lib/npm" @codeharbor/agent-playbook@0.4.2 ||
        warn "Could not install apb (Claude failure hook)."
}

install_yazi() {
    # Not packaged in Debian 13. Static release binary, x86_64 only.
    command -v yazi >/dev/null 2>&1 && return 0
    [ "$(uname -m)" = x86_64 ] || return 0
    command -v unzip >/dev/null 2>&1 || return 0
    say "Installing yazi from the GitHub release..."
    if retry curl -fSL --progress-bar \
        "https://github.com/sxyazi/yazi/releases/latest/download/yazi-x86_64-unknown-linux-musl.zip" \
        -o "$tmp/yazi.zip" && unzip -oq "$tmp/yazi.zip" -d "$tmp/yazi"; then
        mkdir -p "$HOME/.local/bin"
        install -m 755 "$tmp"/yazi/*/yazi "$tmp"/yazi/*/ya "$HOME/.local/bin/"
    else
        warn "Could not install yazi (optional)."
    fi
}

install_local_overrides() {
    if [ ! -f "$HOME/.zshrc.local" ] && [ -f "$HOME/.zshrc.local.example" ]; then
        say "Creating ~/.zshrc.local from the example..."
        cp "$HOME/.zshrc.local.example" "$HOME/.zshrc.local"
        chmod 600 "$HOME/.zshrc.local"
    fi
}

# Init system: systemd, OpenRC or runit. Without systemd, Sway starts the user
# services itself (~/.config/sway/scripts/session-services).
has_systemd() { [ -d /run/systemd/system ]; }
if has_systemd; then INIT=systemd
elif command -v rc-update >/dev/null 2>&1; then INIT=openrc
elif [ -d /etc/runit/sv ]; then INIT=runit SV=/etc/runit/sv ENABLED=/etc/runit/runsvdir/default  # Artix
elif [ -d /etc/sv ] && [ -d /var/service ]; then INIT=runit SV=/etc/sv ENABLED=/var/service  # Void
else INIT=none
fi

# svc_enable NAME [RUNIT_NAME]: start a system service now and at every boot.
svc_enable() {
    case "$INIT" in
        systemd) as_root systemctl enable --now "$1.service" >/dev/null 2>&1 ;;
        openrc) as_root rc-update add "$1" default >/dev/null 2>&1 && as_root rc-service "$1" start >/dev/null 2>&1 ;;
        runit) [ -d "$SV/${2:-$1}" ] && { [ -e "$ENABLED/${2:-$1}" ] || as_root ln -s "$SV/${2:-$1}" "$ENABLED/"; } ;;
        *) false ;;
    esac || warn "Could not enable the $1 service ($INIT)."
}

enable_system_services() {
    [ "$INIT" = systemd ] || svc_enable dbus
    svc_enable NetworkManager
    case "$INIT" in
        systemd) svc_enable bluetooth ;;
        *) svc_enable bluetoothd ;;
    esac
    # Artix has elogind; its package enables the service.
    if [ -d /etc/runit/sv/elogind ] || [ -e /etc/init.d/elogind ]; then return 0; fi
    # No logind: Sway gets the seat from seatd, open to the seat group.
    if [ "$INIT" != systemd ] && command -v seatd >/dev/null 2>&1; then
        svc_enable seatd
        for group in _seatd seat video; do
            getent group "$group" >/dev/null 2>&1 && as_root usermod -aG "$group" "$(id -un)" || true
        done
    fi
}

enable_music() {
    has_systemd || return 0  # session-services starts mpd under Sway
    # mpd runs per user (~/.config/mpd/mpd.conf), so turn off the system-wide units.
    as_root systemctl disable --now mpd.service mpd.socket >/dev/null 2>&1 || true
    systemctl --user enable mpd.service mpDris2.service music-watch.service >/dev/null 2>&1 ||
        warn "Could not enable music services. Run after login: systemctl --user enable --now mpd mpDris2 music-watch"
}

enable_phone_watch() {
    has_systemd || return 0
    systemctl --user enable phone-watch.service >/dev/null 2>&1 ||
        warn "Could not enable phone-watch. Run after login: systemctl --user enable --now phone-watch"
}

enable_ssh_agent() {
    # Sway runs ssh-add against $XDG_RUNTIME_DIR/openssh_agent at login.
    has_systemd || return 0  # session-services starts ssh-agent under Sway
    systemctl --user enable ssh-agent.socket >/dev/null 2>&1 ||
        warn "Could not enable ssh-agent.socket. Run after login: systemctl --user enable --now ssh-agent.socket"
}

install_killswitch() {
    # Rejects direct Anthropic traffic for all users, so Claude only works
    # through the local proxy (127.0.0.1:10808). Remove: sudo systemctl disable --now claude-killswitch
    src="$HOME/packages"
    [ -f "$src/claude-killswitch.nft" ] || return 0
    nft=$(command -v nft || printf /usr/sbin/nft)
    if [ ! -x "$nft" ]; then
        warn "nft not found; skipping the Claude killswitch."
        return 0
    fi
    say "Installing the Claude killswitch..."
    uid=$(id -u)
    sed "s|__UID__|$uid|g" "$src/claude-killswitch.nft" >"$tmp/claude-killswitch.nft"
    {
        as_root install -d -m 755 /etc/nftables.d &&
        as_root install -m 644 "$tmp/claude-killswitch.nft" /etc/nftables.d/claude-killswitch.nft &&
        case "$INIT${SV:-}" in
            systemd)
                as_root install -m 644 "$src/claude-killswitch.service" /etc/systemd/system/claude-killswitch.service &&
                as_root systemctl daemon-reload &&
                as_root systemctl enable --now claude-killswitch.service ;;
            openrc|runit/etc/runit/sv)
                # The "local" service (OpenRC) or runit stage 2 (Artix) runs /etc/local.d/*.start at boot.
                printf '#!/bin/sh\n%s -f /etc/nftables.d/claude-killswitch.nft\n' "$nft" >"$tmp/ks.start" &&
                as_root install -d -m 755 /etc/local.d &&
                as_root install -m 755 "$tmp/ks.start" /etc/local.d/claude-killswitch.start &&
                { [ "$INIT" = runit ] || as_root rc-update add local default >/dev/null; } &&
                as_root "$nft" -f /etc/nftables.d/claude-killswitch.nft ;;
            runit*)
                # Void runs /etc/rc.local at the end of boot.
                line="$nft -f /etc/nftables.d/claude-killswitch.nft"
                { grep -qxF "$line" /etc/rc.local 2>/dev/null ||
                    printf '%s\n' "$line" | as_root tee -a /etc/rc.local >/dev/null; } &&
                as_root "$nft" -f /etc/nftables.d/claude-killswitch.nft ;;
            *) false ;;
        esac
    } || warn "Could not install the Claude killswitch ($INIT)."
}

link_fd() {
    if command -v fdfind >/dev/null 2>&1 && ! command -v fd >/dev/null 2>&1; then
        mkdir -p "$HOME/.local/bin"
        ln -sf "$(command -v fdfind)" "$HOME/.local/bin/fd"
    fi
}

install_shell
install_omz
install_tpm
install_aria2_config
install_local_overrides
link_fd
enable_ssh_agent
install_killswitch
install_yazi
install_neovim_plugins
if [ "$PROFILE" = desktop ]; then
    enable_system_services
    install_fonts
    enable_music
    enable_phone_watch
    install_tui_tools
    install_uv
    install_v2rayn
    install_wiremix
fi
install_rtk
install_claude_tools

if command -v zsh >/dev/null 2>&1; then
    zsh -n "$HOME/.zshrc" || warn "~/.zshrc contains a syntax error."
fi

if [ -n "$warnings" ]; then
    printf '\nThese steps FAILED or were skipped:%s\n\n' "$warnings" >&2
fi

if [ "$backed_up" -eq 1 ]; then
    say "Previous conflicting files were backed up to: $backup"
fi

if [ "$PROFILE" = desktop ]; then
    say "Setup complete. Log out and back in, then start Sway."
else
    say "Setup complete. Log out and back in for zsh."
fi
say "Review README.md for optional tools, secrets, and post-install checks."
