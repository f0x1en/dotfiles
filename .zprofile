
# Hermes Agent command
case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) export PATH="$HOME/.local/bin:$PATH" ;; esac

# Cargo-installed tools (wiremix, bluetui, wlctl) must be visible to Sway
case ":$PATH:" in *":$HOME/.cargo/bin:"*) ;; *) export PATH="$HOME/.cargo/bin:$PATH" ;; esac

# No logind (Void, Alpine without elogind): Sway needs a private runtime dir
if [ -z "${XDG_RUNTIME_DIR:-}" ]; then
    export XDG_RUNTIME_DIR="/tmp/$(id -u)-runtime"
    mkdir -p -m 700 "$XDG_RUNTIME_DIR"
    # Refuse a dir another user made first (or a symlink): /tmp is shared.
    if [ -L "$XDG_RUNTIME_DIR" ] || [ ! -O "$XDG_RUNTIME_DIR" ]; then
        echo "zprofile: $XDG_RUNTIME_DIR is not yours, not using it" >&2
        unset XDG_RUNTIME_DIR
    else
        chmod 700 "$XDG_RUNTIME_DIR"
    fi
fi
