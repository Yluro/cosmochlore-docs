---
title: Installation
tags:
  - getting-started
---

## Precompiled binaries

Precompiled binaries for the most common operating systems are available on the [releases page](https://github.com/Yluro/cosmochlore/releases).

| Platform              | File                                                                                                                                                    |
| --------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Windows (x86_64)      | [`cosmochlore-x86_64-pc-windows-msvc.zip`](https://github.com/Yluro/cosmochlore/releases/latest/download/cosmochlore-x86_64-pc-windows-msvc.zip)           |
| macOS (Apple Silicon) | [`cosmochlore-aarch64-apple-darwin.tar.gz`](https://github.com/Yluro/cosmochlore/releases/latest/download/cosmochlore-aarch64-apple-darwin.tar.gz)         |
| macOS (Intel)         | [`cosmochlore-x86_64-apple-darwin.tar.gz`](https://github.com/Yluro/cosmochlore/releases/latest/download/cosmochlore-x86_64-apple-darwin.tar.gz)           |
| Linux (x86_64)        | [`cosmochlore-x86_64-unknown-linux-gnu.tar.gz`](https://github.com/Yluro/cosmochlore/releases/latest/download/cosmochlore-x86_64-unknown-linux-gnu.tar.gz) |

Each archive contains a single executable. Put it in a folder on your system `PATH` so you can call `cosmochlore` from anywhere.

### Windows

1. Download `cosmochlore-x86_64-pc-windows-msvc.zip` from the [releases page](https://github.com/Yluro/cosmochlore/releases/latest).
2. Extract `cosmochlore.exe` to a permanent folder, for example `%LOCALAPPDATA%\Programs\cosmochlore`.
3. Add that folder to your user `PATH`:
   1. Press <kbd>Win</kbd>, search for **Edit environment variables for your account** and open it.
   2. Select **Path** under *User variables*, click **Edit** > **New** and paste the folder path.
   3. Click **OK** in every dialog.
4. Open a **new** terminal so it picks up the updated `PATH`.

### macOS

Pick the archive that matches your Mac: `aarch64` for Apple Silicon (M1 and newer), `x86_64` for Intel. Run `uname -m` if you are not sure (`arm64` means Apple Silicon). Extract it, move `cosmochlore` to `~/.local/bin` and add that folder to your `PATH`.

> [!warning] Gatekeeper
> If you downloaded the archive with a browser, macOS may block the binary because it is not signed ("cannot be opened because the developer cannot be verified"). Remove the quarantine flag:
>
> ```bash
> xattr -d com.apple.quarantine ~/.local/bin/cosmochlore
> ```

### Linux

Extract the archive, move `cosmochlore` to `~/.local/bin` and make sure that folder is in your `PATH`. To install for all users instead, move the binary to `/usr/local/bin` with `sudo mv cosmochlore /usr/local/bin/`.

> [!note]
> The Linux binary is built against glibc. If you are on a musl-based distribution (such as Alpine) or another architecture, [[#Build from source|build from source]].

### Installation scripts

The scripts below download the latest release, install the binary and add its folder to your `PATH`. Running them again replaces an older install.

#### Windows (PowerShell)

<a href="scripts/install-cosmochlore.ps1" download>Download</a> `install-cosmochlore.ps1` and run it. If PowerShell refuses to run it, use `powershell -ExecutionPolicy Bypass -File .\install-cosmochlore.ps1` or run as administrator.

> [!example]- Windows (PowerShell)
>
> The script installs cosmochlore.exe into %APPDATA%\Local\Programs\cosmochlore
> 
> ```powershell
> $dir = "$env:LOCALAPPDATA\Programs\cosmochlore"
> New-Item -ItemType Directory -Force $dir | Out-Null
> $tmp = Join-Path $env:TEMP "cosmochlore-install"
> Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
> New-Item -ItemType Directory $tmp | Out-Null
> Invoke-WebRequest https://github.com/Yluro/cosmochlore/releases/latest/download/cosmochlore-x86_64-pc-windows-msvc.zip -OutFile "$tmp\cosmochlore.zip"
> Expand-Archive "$tmp\cosmochlore.zip" -DestinationPath $tmp
> Copy-Item "$tmp\cosmochlore.exe" $dir -Force   # replaces an older install, if any
> Remove-Item $tmp -Recurse -Force
>
> $userPath = [Environment]::GetEnvironmentVariable("Path", "User")
> $entries = $userPath -split ";" | Where-Object { $_ }
> if ($entries -notcontains $dir) {
>     [Environment]::SetEnvironmentVariable("Path", (($entries + $dir) -join ";"), "User")
> }
> ```

#### macOS

<a href="scripts/install-cosmochlore-macos.sh" download>Download</a> `install-cosmochlore-macos.sh` and run `bash install-cosmochlore-macos.sh`.

> [!example]- MacOS (bash)
>
> The script picks the archive for your Mac (Apple Silicon or Intel), installs `cosmochlore` into `~/.local/bin` and adds that folder to your `PATH` in `~/.zshrc`.
>
> ```bash
> #!/usr/bin/env bash
> set -euo pipefail
>
> # aarch64 for Apple Silicon, x86_64 for Intel
> case "$(uname -m)" in
>     arm64) arch=aarch64 ;;
>     x86_64) arch=x86_64 ;;
>     *) echo "Unsupported architecture: $(uname -m)" >&2; exit 1 ;;
> esac
> archive="cosmochlore-$arch-apple-darwin.tar.gz"
> dir="$HOME/.local/bin"
>
> tmp="$(mktemp -d)"
> trap 'rm -rf "$tmp"' EXIT
> curl -fsSL "https://github.com/Yluro/cosmochlore/releases/latest/download/$archive" -o "$tmp/$archive"
> tar -xzf "$tmp/$archive" -C "$tmp"
> mkdir -p "$dir"
> mv -f "$tmp/cosmochlore" "$dir/"   # replaces an older install, if any
> chmod +x "$dir/cosmochlore"
>
> # Add ~/.local/bin to PATH in ~/.zshrc (zsh is the default shell on macOS)
> case ":$PATH:" in
>     *":$dir:"*) ;;
>     *) echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.zshrc" ;;
> esac
>
> echo "Installed cosmochlore to $dir. Open a new terminal to use it."
> ```

#### Linux

<a href="scripts/install-cosmochlore-linux.sh" download>Download</a> `install-cosmochlore-linux.sh` and run `bash install-cosmochlore-linux.sh`.

> [!example]- Linux (bash)
>
> The script installs `cosmochlore` into `~/.local/bin` and, if that folder is not in your `PATH` yet, adds it to `~/.bashrc` (or `~/.zshrc` if zsh is your shell).
>
> ```bash
> #!/usr/bin/env bash
> set -euo pipefail
>
> [ "$(uname -m)" = x86_64 ] || { echo "No precompiled binary for $(uname -m). Build from source instead." >&2; exit 1; }
> archive="cosmochlore-x86_64-unknown-linux-gnu.tar.gz"
> dir="$HOME/.local/bin"
>
> tmp="$(mktemp -d)"
> trap 'rm -rf "$tmp"' EXIT
> curl -fsSL "https://github.com/Yluro/cosmochlore/releases/latest/download/$archive" -o "$tmp/$archive"
> tar -xzf "$tmp/$archive" -C "$tmp"
> mkdir -p "$dir"
> mv -f "$tmp/cosmochlore" "$dir/"   # replaces an older install, if any
> chmod +x "$dir/cosmochlore"
>
> # Add ~/.local/bin to PATH in the shell configuration, if it is not there yet
> case ":$PATH:" in
>     *":$dir:"*) ;;
>     *)
>         case "${SHELL:-}" in
>             */zsh) rc="$HOME/.zshrc" ;;
>             *) rc="$HOME/.bashrc" ;;
>         esac
>         echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$rc"
>         ;;
> esac
>
> echo "Installed cosmochlore to $dir. Open a new terminal to use it."
> ```

## Build from source

If there is no released binary for your operating system or architecture, or prefer to compile the program, you can build Cosmochlore from source.
You will need [Git](https://git-scm.com/) and the Rust compiler and toolchain (including `cargo`, Rust's package manager and build tool). The easiest way to get Rust and `cargo` is through [`rustup`](https://rustup.rs/).

```bash
git clone https://github.com/Yluro/cosmochlore
cd cosmochlore
git checkout "$(git describe --tags --abbrev=0)"
cargo build --release
```

The compiled binary is written to `target/release/cosmochlore`.

> [!tip] Experimental versions
> The `master` branch contains experimental features. To use them, skip the `git checkout` line, which switches to the latest release.

## Troubleshooting

```bash
cosmochlore --version
cosmochlore help
```
