#!/usr/bin/env bash
set -euo pipefail

[ "$(uname -m)" = x86_64 ] || { echo "No precompiled binary for $(uname -m). Build from source instead." >&2; exit 1; }
archive="cosmochlore-x86_64-unknown-linux-gnu.tar.gz"
dir="$HOME/.local/bin"

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
curl -fsSL "https://github.com/Yluro/cosmochlore/releases/latest/download/$archive" -o "$tmp/$archive"
tar -xzf "$tmp/$archive" -C "$tmp"
mkdir -p "$dir"
mv -f "$tmp/cosmochlore" "$dir/"   # replaces an older install, if any
chmod +x "$dir/cosmochlore"

# Add ~/.local/bin to PATH in the shell configuration, if it is not there yet
case ":$PATH:" in
    *":$dir:"*) ;;
    *)
        case "${SHELL:-}" in
            */zsh) rc="$HOME/.zshrc" ;;
            *) rc="$HOME/.bashrc" ;;
        esac
        echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$rc"
        ;;
esac

echo "Installed cosmochlore to $dir. Open a new terminal to use it."
