#!/usr/bin/env bash
# usage: decode.sh <image> <WxH+X+Y>   prints QR contents, or nothing
set -uo pipefail

tmp="$(mktemp --suffix=.png -p "$(dirname "$1")")"
trap 'rm -f "$tmp"' EXIT

# plain, then upscaled (tiny codes), then inverted (light-on-dark codes)
for ops in "" "-resize 300%" "-negate"; do
    # shellcheck disable=SC2086
    magick "$1" -crop "$2" +repage $ops -bordercolor white -border 24 "$tmp" || exit 1
    zbarimg -q --raw -Sdisable -Sqrcode.enable "$tmp" && exit 0
done
exit 0
