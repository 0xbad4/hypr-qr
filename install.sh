#!/usr/bin/env bash
set -euo pipefail
src="$(dirname "$(readlink -f "$0")")"
app="$HOME/.config/quickshell/hyprqr"
bin="$HOME/.local/bin"

mkdir -p "$(dirname "$app")" "$bin"
chmod +x "$src/scripts/"*
ln -sfn "$src" "$app"
ln -sfn "$app/scripts/hyprqr" "$bin/hyprqr"

cat <<'MSG'
Installed ~/.local/bin/hyprqr. To bind it, add this line to your Hyprland Lua config yourself:

  hl.bind("SUPER + SHIFT + Q", "~/.local/bin/hyprqr"))
MSG
