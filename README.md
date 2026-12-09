# Mango — Personal Configuration

Personal [MangoWM](https://github.com/DreamMaoMao/mango) configuration for Arch Linux, adapted from my i3/Sway setups.

## Structure

```text
.config/mango/
├── README.md
├── config.conf         Main config; sources the modules below
├── effects.conf
├── animations.conf
├── layouts.conf
├── workspaces.conf     Tags (10), overview settings, tag layouts
├── monitors.conf       DP-3 scaling (1.25) and XWayland DPI
├── misc.conf
├── input.conf
├── appearance.conf
├── rules.conf          Window/layer rules ported from i3
├── bindings.conf       Super-first key/mouse bindings
├── scripts/
│   └── autostart.sh    Volume, Waybar, Mako, polkit, wallpaper
├── kitty/              Kitty config and themes
├── waybar/            Waybar config and style
└── mako/              Mako notification config
```

## Notes

- Validate with `mango -p`; reload live with `mmsg dispatch reload_config`.
- Super is the primary modifier; Alt is only a fallback.
- `DP-3` (2560x1440) uses scale `1.25` → logical 2048x1152.
- `Super+Enter` launches Kitty with `kitty/kitty.conf`.
- Autostart runs via `exec_once` in `config.conf`.
