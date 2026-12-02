# Hyprland / HyDE config — Valieria's setup

<div align="center">

**A fork of [HyDE-Project/HyDE](https://github.com/HyDE-Project/HyDE) with a complete,
working desktop config merged in.** Clone it, run the installer, and you get this whole
setup: Hyprland (Lua config), hyprlock, hypridle, hyprsunset, waybar, swaync, dunst,
wlogout, rofi, cava, wallbash theming, uwsm environment, and the multi-GPU helper
scripts.

<a href="https://discord.gg/AYbJ9MJez7">
    <img alt="HyDE Discord" src="https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Fdiscordapp.com%2Fapi%2Finvites%2FmT5YqjaJFh%3Fwith_counts%3Dtrue&query=%24.approximate_member_count&suffix=%20members&style=for-the-badge&logo=discord&logoSize=auto&label=The%20HyDe%20Project&labelColor=ebbcba&color=c79bf0">
</a>

</div>

---

## Quick start

```bash
git clone https://gitea.home/Valieria/hyprland-config.git
cd hyprland-config
./Scripts/install.sh          # packages + configs + services
```

Useful flags:

| Flag | Does |
|---|---|
| `-r` | restore the dotfiles only (no package install) |
| `-i` | install packages only |
| `-d` | install with defaults, no prompts |
| `-p` | pre-install (sets up the Python env that `deez-dots` needs) |
| `-n` | skip all Nvidia actions |
| `-m` | skip theme installation |
| `-t` | dry run, nothing is executed |
| `-s` | enable the systemd services |
| `--help` | full usage |

If `-r` fails with "deez-dots not found", run `./Scripts/install.sh -p` first.

> Take a restore point (Timeshift or similar) before running the installer.

## What is in this fork

Everything upstream HyDE ships is kept as-is. The differences are the configs under
`Configs/` and the manifests in `Scripts/dots/` that deploy them.

**Configs replaced with the ones actually running on this machine**

| Path | Contents |
|---|---|
| `Configs/.config/hypr/` | `hyprland.lua` (custom binds, PATH fix, GPU env line), `hypridle.conf` (no idle listeners — the PC never dims or locks on idle), `hyprlock.conf`, `hyprsunset.conf`, `animations.conf`, `monitors.lua`/`monitors.conf`, every `hyprlock/` layout, `shaders/` (incl. `hard-pink-blue.frag`), `themes/colors.conf` |
| `Configs/.config/waybar/` | `config.jsonc`, `style.css`, `theme.css`, `user-style.css`, `includes/`, `styles/` |
| `Configs/.config/swaync/` | notification config + styles (adds `theme.css`) |
| `Configs/.config/dunst/`, `wlogout/`, `rofi/` | notification daemon, logout menu, rofi theme |
| `Configs/.config/cava/` | audio visualiser config + shaders (new: upstream ships none) |
| `Configs/.config/uwsm/` | session environment, including the GPU detection file |
| `Configs/.config/Kvantum/`, `nwg-look/`, `xsettingsd/`, `.gtkrc-2.0` | Wallbash-Gtk theming instead of Catppuccin-Mocha |
| `Configs/.local/bin/` | `gpuswap`, `gpupick`, `discord-gpu` |
| `Configs/.config/gpupick.conf`, `discord-flags.conf` | GPU pinning state and Discord launch flags |

**Manifest changes** (so the installer actually deploys the new files)

- `Scripts/dots/hyprland.toml` — added `animations.conf`, `monitors.lua`, `monitors.conf`
- `Scripts/dots/hyde.toml` — syncs the three GPU scripts (with `chmod +x`), preserves
  `gpupick.conf` and `discord-flags.conf`
- `Scripts/dots/waybar.toml` — also deploys `styles/`
- `Scripts/dots/cava.toml` — new dot for the cava config, included in
  `Scripts/dots-groups/core.toml` and `dots.toml`

Untouched upstream dots: kitty, zsh/fish, lsd, fastfetch, pypr, satty, dolphin, vim,
libinput-gestures, and `Configs/.local/share/hypr/lua/` (HyDE's own defaults, which are
overwritten on every HyDE update).

## Nothing here is tied to this PC

No absolute home paths, no hard-coded monitor, no hard-coded GPU:

- `hyprlock.conf` uses `$HOME/...`, same as upstream
- `monitors.lua` / `monitors.conf` use the wildcard rule (`preferred, auto, auto`); the
  monitor on this box is left as a commented example
- `waybar/includes/includes.json` seeds a `~/.local/share/waybar/modules/*json*` glob —
  HyDE regenerates it with absolute paths on the first layout/theme pass
- `waybar/style.css` and `swaync/theme.css` use relative imports; wallbash rewrites them
  with absolute paths when a theme is applied
- `gpupick.conf` ships with `PINNED=` empty, and `discord-gpu` falls back to
  `gpupick --detect`, which auto-picks the card in the narrower slot
- `dunst/dunstrc` has the wallbash-generated icon paths commented out; wallbash writes
  them per machine

## Keybinds added on top of HyDE's defaults

| Bind | Action |
|---|---|
| `SUPER + T` | Konsole |
| `SUPER + B` | Vivaldi |
| `SUPER + D` | Discord (through the GPU wrapper) |
| `SUPER + C` | VS Code |
| `SUPER + N` | Kate |
| `SUPER + E` | Dolphin |
| `SUPER + R` | Pavucontrol |
| `SUPER + S` | Steam |
| `ALT + ,` | toggle Discord mute |

Also in `hyprland.lua`: blur and window transparency forced off, and LACT forced opaque.
Press `SUPER + /` to list every bind that is actually loaded.

## Multi-GPU scripts

For a machine with more than one GPU, where one card should draw the desktop and the
others only compute:

```bash
gpuswap            # interactive picker; writes AQ_DRM_DEVICES for Hyprland
gpuswap status     # show the cards
gpupick            # pin KWin + Discord to one card, hide the rest
gpupick --detect   # print the PCI address of the secondary GPU
discord-gpu        # launch Discord seeing only the pinned GPU (needs bubblewrap)
```

`discord-gpu` also needs `mullvad-exclude` if you use Mullvad; it is skipped when absent.

## Before you run it on someone else's machine

- `Scripts/install.sh` is Arch/AUR oriented (yay/paru); other distros are not fully
  covered by upstream yet.
- The `language-packs` and `tests` directories are git submodules pointing at GitHub —
  run `git submodule update --init` after cloning if you want them.
- Delete or edit the wallpaper-derived colours in `Configs/.config/hypr/themes/colors.conf`
  if you don't use wallbash; it is regenerated on the first theme pass anyway.

## Credits

Upstream: [HyDE-Project/HyDE](https://github.com/HyDE-Project/HyDE) — all of the
installer, wallbash, waybar modules and HyDE defaults come from them. License is the
same as upstream (see `LICENSE`).
