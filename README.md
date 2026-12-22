# hyprqr

Read a QR code straight off screen.

![](Screenshot.png)

## Requirements
| Package | Used for |
| --- | --- |
| quickshell 0.2+ | interface |
| hyprland | compositor, monitor list |
| grim | screen capture |
| imagemagick 7 | cropping |
| zbar | QR decoding |
| wl-clipboard | copy |
| xdg-utils | open links |
| libnotify (optional) | missing-dependency notice |

Arch: `sudo pacman -S quickshell grim imagemagick zbar wl-clipboard xdg-utils libnotify`

## Try it without installing

```bash
bash scripts/hyprqr
```

## Install

```bash
bash install.sh
```

```lua
hl.bind("SUPER + SHIFT + Q", hl.dsp.exec_cmd("~/.local/bin/hyprqr"))
```

## Controls

| Input | Action |
| --- | --- |
| Drag | select a region |
| `C` / `Enter` | copy result |
| `Esc` / right-click | close |

## Uninstall
    rm ~/.local/bin/hyprqr ~/.config/quickshell/hyprqr

Then remove the bind line you added.

## License
[MIT](LICENSE)
