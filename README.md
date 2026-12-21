# MangoWM Dotfiles

A personal [MangoWM](https://github.com/DreamMaoMao/mango) configuration for Arch
Linux: modular compositor settings, a Waybar bar, Wofi launcher, Mako
notifications, Kitty, and small helpers for screenshots, networking, volume, and
layout resets.

[![WM: MangoWM](https://img.shields.io/badge/WM-MangoWM-6a9fb5?style=flat-square)](https://github.com/DreamMaoMao/mango)
[![Bar: Waybar](https://img.shields.io/badge/bar-Waybar-4c9a2a?style=flat-square)](https://github.com/Alexays/Waybar)
[![OS: Arch Linux](https://img.shields.io/badge/OS-Arch%20Linux-1793d1?style=flat-square&logo=archlinux&logoColor=white)](https://archlinux.org/)
[![Scripts: bash](https://img.shields.io/badge/scripts-bash-4eaa25?style=flat-square&logo=gnubash&logoColor=white)](#scripts)

The checkout lives at `~/dotfiles/mangowm/.config/mango` and is symlinked to
`~/.config/mango`. Keybindings and Waybar refer to the `~/.config/mango` path,
while the scripts resolve the repository from their own location
(`BASH_SOURCE`), so they also work from a plain clone.

## Features

- Super-first keybindings, with 9 tags, dwindle as the default layout, and a
  scrollable workspace overview.
- Waybar on top with workspaces, layout symbol, idle inhibitor, MPRIS, clock,
  CPU/RAM/GPU/VRAM, audio, network, and tray.
- `custom/network` works with either **dhcpcd** or **NetworkManager**; the
  built-in Waybar `network` module is not used.
- Screenshots: `Print` for a region through `slurp` + `grim` + `swappy`;
  `Super + Print` for every output through `grim`.
- Autostart for PipeWire, Waybar, Mako, the MATE polkit agent, and `swaybg`.
- i3-style window rules: app-to-tag assignments, follow-focus on open, and a
  floating-app list.
- Theme-driven styling: one palette feeds MangoWM, Waybar, Wofi, Mako, and
  Kitty. Nine themes ship; Nord is the generator default, and
  `Super + Shift + T` switches themes from Wofi.

## Installation

### Requirements

- Arch Linux with a Wayland session.
- `mangowm` for `mango` and `mmsg`.
- A Nerd Font for the bar and launcher icons: `ttf-jetbrains-mono-nerd`.

Install the core packages:

```bash
sudo pacman -S --needed \
  mangowm waybar wofi mako swaybg kitty thunar \
  jq libnotify grim slurp swappy pamixer playerctl \
  mate-polkit pipewire wireplumber pipewire-pulse libpulse xorg-xrdb \
  ttf-jetbrains-mono-nerd
```

Optional packages for click actions:

```bash
sudo pacman -S --needed htop nvtop pavucontrol-qt
```

`htop` is used by the CPU and memory modules, `nvtop` by the GPU and VRAM
modules (both open in Kitty). `pavucontrol-qt` is
used by the right-click actions on the two audio modules. The GPU modules use
`nvidia-smi` from `nvidia-utils`; the helper scripts live in `scripts/`.

### Network backend

The config supports both backends, but only one should manage the link:

```bash
# dhcpcd
sudo systemctl enable --now dhcpcd

# or NetworkManager
sudo systemctl enable --now NetworkManager
sudo pacman -S --needed networkmanager network-manager-applet
```

`network-manager-applet` provides `nm-connection-editor`, used by the network
click handler when NetworkManager is active. This machine currently uses `dhcpcd`.

### Install the config

Clone directly into the config directory:

```bash
git clone https://github.com/funny-netizen/mango.git ~/.config/mango
```

Or keep a dotfiles checkout elsewhere and symlink it:

```bash
git clone https://github.com/funny-netizen/mango.git \
  ~/dotfiles/mangowm/.config/mango
ln -s ~/dotfiles/mangowm/.config/mango ~/.config/mango
```

If `~/.config/mango` already exists, move it aside before creating the symlink.

### Start and validate

Select **Mango** in your display manager, or run `mango` from a TTY. Then check
the config:

```bash
mango -p
python3 -m json.tool waybar/config >/dev/null
bash -n scripts/*.sh
```

A clean parse exits `0`. For live reloads:

```bash
mmsg dispatch reload_config   # Mango only
bash scripts/reload.sh        # Mango and Waybar (also Super + Shift + R)
```

## Usage

### Keybindings

`Super` is the primary modifier. `Alt` appears only as a fallback or in
`Super + Alt` combinations.

| Key | Action |
| --- | --- |
| `Super + Return` | Kitty with `kitty/kitty.conf` |
| `Super + d` | Wofi application launcher |
| `Super + /` | Show the keybindings list in Wofi |
| `Super + e` | Thunar |
| `Super + Shift + R` | Reload Mango and restart Waybar |
| `Super + Shift + T` | Pick a theme in Wofi and apply it |
| `Super + q` | Close the focused window |
| `Super + Shift + Q` | Quit Mango |
| `Print` | Region screenshot, then Swappy |
| `Super + Print` | Full screenshot with `grim` |
| `Super + Tab` | Toggle the workspace overview |
| `Super + Shift + Tab` | Cycle the overview selection (`overcircle`) |

Window focus and movement:

| Key | Action |
| --- | --- |
| `Super + {Left,Right,Up,Down}` | Focus in that direction |
| `Super + Shift + {Left,Right,Up,Down}` | Move the window in that direction |
| `Super + Ctrl + Left/Right` | Previous/next occupied tag |
| `Super + Ctrl + Shift + Left/Right` | Send the window to the previous/next tag |
| `Super + {1..9}` | View tag 1–9 |
| `Super + Shift + {1..9}` | Move the window to tag 1–9 |
| `Super + Shift + [` / `]` | Focus the previous/next monitor |
| `Super + Alt + Shift + Left/Right` | Send the window to the previous/next monitor |

Window state:

| Key | Action |
| --- | --- |
| `Super + Space` | Toggle floating |
| `Super + g` | Toggle global (visible on every tag) |
| `Super + a` | Toggle maximize |
| `Super + f` | Toggle fullscreen |
| `Super + Shift + F` | Toggle fake fullscreen |
| `Super + i` / `Super + Shift + I` | Minimize / restore minimized |
| `Super + o` | Toggle overlay |
| `Super + z` | Toggle the scratchpad |
| `Super + Shift + X` / `Z` | Increase/decrease gaps by 3 px |
| `Super + Shift + G` | Toggle gaps |
| `Super + Ctrl + Alt + {arrows}` | Move a floating window by 50 px |
| `Super + Alt + {arrows}` | Resize a floating window by 50 px |

Layouts:

| Key | Action |
| --- | --- |
| `Super + L` | Pick a layout in Wofi and apply it |
| `Super + Shift + L` | Cycle layout |
| `Super + Alt + L` | Reset the active tag to its `tag_rule` layout |
| `Super + Shift + Return` | Toggle the dwindle split direction |
| `Super + Alt + E` | Set the scroller proportion to `1.0` |
| `Super + Alt + X` | Cycle the scroller proportion preset |
| `Super + Ctrl + Alt + Shift + {arrows}` | Move a window in the scroller stack |

The layout picker lists `icon  name<TAB>short definition`, with the active
layout marked `(current)`. Entries come from `mmsg get layouts`, so new layouts
appear automatically.

Mouse and touchpad:

- `Super + left drag` moves a window; `Super + right drag` resizes it.
- Middle click toggles maximize.
- `Super + scroll up/down` switches to the previous/next occupied tag.
- Three-finger swipes focus in that direction.
- Four-finger horizontal swipes switch occupied tags; four-finger up/down
  enters/leaves the workspace overview.

`XF86AudioRaiseVolume`, `XF86AudioLowerVolume`, and `XF86AudioMute` call
`scripts/volume.sh`; volume moves in 5% steps, caps at 100%, and notifies
through Mako.

### Tags and window rules

The config uses 9 tags. All tags default to the `dwindle` layout. Tag
assignments are applied once and follow focus when the app opens:

| Tag | Applications |
| --- | --- |
| 1 | Kitty |
| 2 | Firefox, FireDragon, Helium, LibreWolf |
| 3 | Thunar |
| 4 | Thunderbird, Geany, OnlyOffice, Storyteller Wordcraft |
| 5 | Telegram Desktop |
| 6 | SpartanPort, bbport, Cemu, Ryujinx |
| 7 | Steam, Epic Games Launcher, Lutris, Heroic |
| 8 | Subtitle Edit, Obsidian, LM Studio, Bionic, Strata, OpenCode Desktop |
| 9 | OBS Studio (anchored so Obsidian does not match) |

Floating-by-default apps include Yad, mpv, feh, Xarchiver, Prism, Viewnior,
calculator, pavucontrol, `nm-connection-editor`, Qt tools, Lxtask, Arandr,
Lxappearance, nwg-look, GParted, Timeshift, KeePassXC, Simple Scan, Xfburn,
`alsamixer`, and the printer tool. Thunar without ` - Thunar` is also floated.

Helper terminals opened from the bar (htop, nvtop, network info) use the
`mango-float` app ID and float at 1280×720 (16:9) on the active tag.

### Screenshots

| Key | Flow |
| --- | --- |
| `Print` | `slurp` selects a region, `grim` captures it, then `swappy` opens for annotation. |
| `Super + Print` | `grim` captures all outputs directly. |

Both write timestamped PNGs to `~/Pictures/Screenshots`:

```text
screenshot-YYYYMMDD-HHMMSS.png
```

Swappy saves through its own config; `screenshot.sh` deliberately does not pass
`-o`, so quitting with Escape/q cancels without writing a file. Press Ctrl+S or
use the Save button to write to `save_dir`. The Swappy config is kept locally at
`swappy/config` in this repo. Swappy has no `--config` flag, so `screenshot.sh`
sets `XDG_CONFIG_HOME=~/.config/mango` for the process (Swappy reads
`$XDG_CONFIG_HOME/swappy/config`). `~/.config/swappy` also symlinks here, so
launching Swappy directly uses the same config. It contains:

```ini
[Default]
save_dir=$HOME/Pictures/Screenshots
save_filename_format=screenshot-%Y%m%d-%H%M%S.png
```

### Waybar

The bar is 44 px tall and takes its colors from the active theme
(`waybar/colors.css`, generated by `scripts/apply-theme.sh`):

| Area | Modules |
| --- | --- |
| Left | Mango workspaces + layout icon (one pill), idle inhibitor, MPRIS |
| Center | Clock |
| Right | CPU, memory, GPU, VRAM, audio input/output, network, tray |

Common interactions:

| Module | Click | Right click / scroll |
| --- | --- | --- |
| Workspaces | Activate | Right: toggle; scroll: previous/next occupied tag |
| Layout | Cycle layout | — |
| Idle inhibitor | Toggle | — |
| MPRIS | Play/pause | Scroll: previous/next track |
| Clock | — | Right: calendar mode |
| Audio input | Mute source | Right: `pavucontrol-qt -t 4` |
| Audio output | Mute sink | Right: `pavucontrol-qt -t 3`; scroll: 5% |
| CPU / memory | `htop` (Kitty) | — |
| GPU / VRAM | `nvtop` (Kitty) | — |
| Network | Open network details/editor | — |
| Tray | Normal tray behavior | — |

The PNG icons in the CPU/RAM/GPU/VRAM groups are clickable too and run the
same commands as their text modules.

Tooltips: the clock shows the monthly calendar (slightly enlarged for a 2K/27"
monitor), CPU lists all 16 logical cores in two columns (0–7 left, 8–15 right),
memory shows used/total, available, and swap, the GPU/VRAM modules show
utilization plus VRAM used/total in MiB, and the mic/speaker modules share the
same layout: a cyan label, the device description, and its volume percentage.

The network module prints an icon plus a tooltip with the backend, interface,
IPv4 address, and gateway. `scripts/network-status.sh` checks
`systemctl is-active` in this order: NetworkManager, then dhcpcd, then a manual
route. With `dhcpcd`, clicking the module opens a Kitty window showing
`ip addr`, routes, and DNS; with NetworkManager it opens
`nm-connection-editor` or an `nmcli` fallback.

### Launcher, terminal, and notifications

- Wofi is launched with explicit `--conf` and `--style` paths because plain
  `wofi` reads `~/.config/wofi`, not this directory.
- Kitty is launched with `-c ~/.config/mango/kitty/kitty.conf`. The config uses
  `JetBrainsMono Nerd Font` at 19 pt, `background_opacity 0.76`, and Alt-based
  splits/tabs. Its `include` line points at `themes/themes-<active>.conf` and
  is switched by `scripts/apply-theme.sh`; Kitty reads palettes directly from
  `kitty/themes/`.
- Mako is started with `-c ~/.config/mango/mako/config`; the config is generated
  from the active theme and is 340 px wide.

## Configuration

### Monitors and scaling

`monitors.conf` makes `DP-3` primary at scale `1.25` and applies scale `1.25` to
other `DP-*` and `HDMI-*` outputs. On this 27-inch 2K display that turns
2560×1440 into a 2048×1152 logical desktop.

XWayland ignores the compositor scale, and `Xft.dpi` is set to `120` (1.25 × 96)
through an `exec_once` rule. Change the monitor name, position, or scale in
`monitors.conf` if your output differs.

### Wallpaper and autostart

`scripts/autostart.sh` starts PipeWire services if needed, sets the default sink
to 50%, restarts Waybar with this config, starts Mako, launches the MATE polkit
agent, and starts `swaybg`.

The wallpaper path is hard-coded:

```text
~/Pictures/Wallpapers/Naughty Dog.jpg
```

Edit that line in `scripts/autostart.sh` before using the config on another
machine. MATE polkit is used because `polkit-gnome` is not installed here.

### Waybar workspace filter

`waybar/config` hard-codes the workspace filter to `DP-3`:

```json
"tag-filter": {
  "DP-3": [1, 2, 3, 4, 5, 6, 7, 8, 9]
}
```

If your monitor has a different name, update the key or the workspace pills will
not appear on that output.

### GPU modules

Waybar has no native GPU/VRAM module, so `custom/gpu-usage` and
`custom/vram-usage` run inline `nvidia-smi --query-gpu=... | awk` pipelines
straight from `waybar/config` — no helper scripts. Each emits one JSON line
with a percentage for the bar and used/total MiB in the tooltip; a missing
`nvidia-smi` yields `0`. Remove both modules from `modules-right` on machines
without an NVIDIA GPU if you do not want the empty/zero readout.

### Themes

Available themes: `nord` (generator default; the active theme is recorded in
`themes/current.env`), `tokyo-night`, `dracula`, Catppuccin `catppuccin-frappe` / `catppuccin-latte` /
`catppuccin-macchiato` / `catppuccin-mocha`, `gruvbox`, and `onedark`. Each has a folder under
`themes/` with one file per component:

```text
themes/nord/
├── palette.env   reference palette and semantic aliases
├── mango.conf    -> theme.conf          (sourced by appearance.conf)
├── waybar.css    -> waybar/colors.css   (imported by waybar/style.css)
├── mako.conf     -> mako/config
└── wofi.css      -> wofi/style.css
```

Kitty is the exception: its palettes already live in `kitty/themes/`. The
generator only switches the `include` line in `kitty/kitty.conf` to
`themes/themes-<name>.conf`; to adjust Kitty colors, edit that file directly
(e.g. `kitty/themes/themes-nord.conf`).

Apply or switch themes — `Super + Shift + T` opens a Wofi picker, or run the
generator directly (no symlinks; fixed target paths are overwritten):

```sh
bash scripts/apply-theme.sh nord     # or: bash scripts/apply-theme.sh <name>
bash scripts/theme-switcher.sh       # Wofi picker used by Super+Shift+T
```

To add a theme, create `themes/<name>/` (copy an existing folder), add
`kitty/themes/themes-<name>.conf`, edit the values, then run the command above.
The active theme is recorded in `themes/current.env`. Set
`APPLY_THEME_NO_RELOAD=1` to generate the files without reloading the session.

Waybar tooltip colors (calendar, CPU, memory, audio) live in `waybar/config`
strings, which CSS cannot reach. Each colored span carries an invisible
`<!--TT_*-->` marker, and `scripts/apply-theme.sh` runs
`scripts/apply-tooltip-colors.sh` to recolor those spans from the active
theme's `palette.env` (`PURPLE`/`CYAN`/`FG2`/`BLUE`/`BG`, with `ACCENT`/`FG`
fallbacks). Without markers the colors stay as written, so the config remains
valid between theme changes; re-run the script (or any theme switch) to
resync.
Every switch triggers a reload: Mango config + Waybar restart (via
`scripts/reload.sh`), `makoctl reload`, and `kitty @ --to unix:@kitty
load-config` (Kitty's configured abstract socket, with a filesystem-socket
fallback).

Kitty still reads its palettes from `kitty/themes/themes-<name>.conf` — that
directory is the source of truth for Kitty colors, not `themes/<name>/`. The
other components are sourced from `themes/<name>/`; when you change a palette,
update both files. `palette.env` is not used for component generation itself,
but `scripts/apply-tooltip-colors.sh` reads it for the Waybar tooltip colors,
so keep it in sync too.

## Repository layout

```text
mangowm/
└── .config/mango/
    ├── config.conf          Entry point; sources the modules below
    ├── effects.conf         Blur, shadows, opacity, corners
    ├── animations.conf      Window/tag animations and curves
    ├── layouts.conf         Dwindle, scroller, master-stack, cycle order
    ├── workspaces.conf      9 tags, overview settings, default layouts
    ├── monitors.conf        DP-3 scaling and XWayland DPI
    ├── misc.conf            Focus, snapping, cursor, drag behavior
    ├── input.conf           Keyboard repeat, layout, trackpad/mouse
    ├── appearance.conf      Gaps, borders; colors are sourced from theme.conf
    ├── theme.conf           Generated MangoWM colors (do not edit)
    ├── themes/              Theme sources; nord is the default
    │   └── nord/            palette.env + per-component color files
    ├── rules.conf           Tag assignments and floating rules
    ├── bindings.conf        Keys, mouse buttons, axis and gestures
    ├── scripts/             Autostart, reload, theme, layout, keys, volume, screenshot, network
    ├── kitty/               Kitty config and themes/themes-<name>.conf palettes
    ├── waybar/              Waybar config, style.css, and generated colors.css
    ├── wofi/                Wofi config and generated stylesheet
    └── mako/                Mako config (generated; do not edit)
```

## Scripts

| Script | Purpose |
| --- | --- |
| `scripts/autostart.sh` | Starts PipeWire, Waybar, Mako, polkit, and the wallpaper. |
| `scripts/reload.sh` | Reloads Mango and restarts Waybar. |
| `scripts/apply-theme.sh` | Generates component configs from `themes/<name>/` and reloads the session. |
| `scripts/apply-tooltip-colors.sh` | Recolors Waybar tooltip markup from the active theme's `palette.env`. |
| `scripts/theme-switcher.sh` | Wofi theme picker bound to `Super+Shift+T`. |
| `scripts/layout-switcher.sh` | Wofi layout picker bound to `Super+L`. |
| `scripts/layout-icon.sh` | Prints the current layout symbol as a Waybar icon. |
| `scripts/reset-layout.sh` | Resolves the active tag's `tag_rule` layout and applies it. |
| `scripts/keys.sh` | Shows the keybinding list in Wofi (`Super+/`). |
| `scripts/screenshot.sh` | `area` (slurp + grim + swappy) or `full` (grim). |
| `scripts/network-status.sh` | Emits Waybar JSON for the active backend and link. |
| `scripts/network-click.sh` | Opens NM editor or a dhcpcd info window. |
| `scripts/volume.sh` | Volume up/down/mute with Mako notifications. |

## Troubleshooting

- **No bar icons or missing glyphs**: install `ttf-jetbrains-mono-nerd` and
  restart Waybar.
- **Network shows disconnected**: confirm exactly one backend is active with
  `systemctl is-active dhcpcd NetworkManager`, then run
  `scripts/network-status.sh` directly.
- **GPU/VRAM modules are blank or always 0**: install `nvidia-utils` and check
  `nvidia-smi`; remove the modules from `waybar/config` if there is no NVIDIA
  GPU.
- **Workspace pills missing**: update the `DP-3` key in the Waybar
  `tag-filter`.
- **Screenshots fail or do not notify**: verify `grim`, `slurp`, and `swappy`
  are installed; check Mako with `pgrep -a mako` for notifications.

## Contributing

This is a personal dotfiles repository and is not accepting pull requests. Fork
it and adapt the monitor names, wallpaper path, app IDs, and package choices to
your own machine.

## License

This repository does not include a `LICENSE` file. It is a personal
configuration shared for reference; add the license you intend to apply before
redistributing it.
