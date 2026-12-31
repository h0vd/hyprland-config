#!/usr/bin/env bash
# One-command setup for a fresh Arch PC: puts this repo's desktop, including the
# selected theme, bar and animations, on the machine it is run on.
#
#   ./setup.sh
#
# Existing configs are moved to ~/.config/cfg_backups/<date>-setup first. For
# partial or dry runs use Scripts/install.sh directly (see its --help).
set -euo pipefail

repo="$(dirname "$(realpath "$0")")"
config="$HOME/.config"
state="$HOME/.local/state/hyde"
data="$HOME/.local/share"

if [ $# -gt 0 ]; then
    echo "setup.sh takes no options; see Scripts/install.sh --help for partial runs." >&2
    exit 1
fi
if [ "$EUID" -eq 0 ]; then
    echo "Run this as your normal user, not root; it asks for sudo when needed." >&2
    exit 1
fi
if ! command -v pacman >/dev/null; then
    echo "This installer needs Arch Linux or an Arch-based distro." >&2
    exit 1
fi
# The installer resolves these itself; a differing value would split the config.
export XDG_CONFIG_HOME="$config" XDG_DATA_HOME="$data" XDG_STATE_HOME="$HOME/.local/state"

echo ":: Updating the system and installing build prerequisites"
sudo pacman -Syu --needed base-devel git python

# The deploy leaves files that already exist alone, so old ones have to move out
# of the way or they would win over the ones in this repo.
backup="$config/cfg_backups/$(date +%y%m%d_%H%M%S)-setup"
mkdir -p "$backup"
for name in hypr waybar rofi dunst swaync wlogout cava kitty uwsm; do
    [ -e "$config/$name" ] && mv "$config/$name" "$backup/"
done
[ -f "$state/staterc" ] && mv "$state/staterc" "$backup/"
# The monitor layout belongs to the machine, so one made here is kept.
for name in monitors.lua monitors.conf; do
    if [ -f "$backup/hypr/$name" ]; then
        mkdir -p "$config/hypr"
        cp "$backup/hypr/$name" "$config/hypr/"
    fi
done
echo ":: Previous configs, if any, are in $backup"

# What is selected in HyDE's menus. The installer applies whatever these say.
mkdir -p "$state/lua_state"
cat >"$state/staterc" <<EOF
HYDE_THEME="Tokyo Night"
HYPR_SHADER="disable"
HYPR_ANIMATION="macos"
rofiStyle="style_7"
enableWallDcol="0"
WAYBAR_LAYOUT_PATH="$data/waybar/layouts/hyprdots/02.jsonc"
WAYBAR_LAYOUT_NAME="02"
WAYBAR_STYLE_PATH="$data/waybar/styles/hyprdots.css"
EOF
cat >"$state/lua_state/animations.lua" <<EOF
local _dir = "$data/hypr/lua/animations"
if not package.path:find(_dir .. "/?.lua", 1, true) then
    package.path = _dir .. "/?.lua;" .. package.path
end
local _ok, _t = pcall(require, "macos")
if not (_ok and type(_t) == "table") then _t = {} end
_t.path = _dir .. "/macos.lua"
_t.key = _t.key or "macos"
return _t
EOF
theme="$config/hyde/themes/Tokyo Night"
mkdir -p "$theme"
ln -sfn "$theme/wallpapers/lowpoly_street.png" "$theme/wall.set"

exec "$repo/Scripts/install.sh"
