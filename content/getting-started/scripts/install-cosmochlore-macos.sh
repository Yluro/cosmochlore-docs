#!/usr/bin/env bash
set -euo pipefail

# aarch64 for Apple Silicon, x86_64 for Intel
case "$(uname -m)" in
    arm64) arch=aarch64 ;;
    x86_64) arch=x86_64 ;;
    *) echo "Unsupported architecture: $(uname -m)" >&2; exit 1 ;;
esac
archive="cosmochlore-$arch-apple-darwin.tar.gz"
dir="$HOME/.local/bin"

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
curl -fsSL "https://github.com/Yluro/cosmochlore/releases/latest/download/$archive" -o "$tmp/$archive"
tar -xzf "$tmp/$archive" -C "$tmp"
mkdir -p "$dir"
mv -f "$tmp/cosmochlore" "$dir/"   # replaces an older install, if any
chmod +x "$dir/cosmochlore"

# Add ~/.local/bin to PATH in ~/.zshrc (zsh is the default shell on macOS)
case ":$PATH:" in
    *":$dir:"*) ;;
    *) echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.zshrc" ;;
esac

echo "Installed cosmochlore to $dir. Open a new terminal to use it."
