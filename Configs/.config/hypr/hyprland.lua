-- ---------------------------------------------------------------------------
-- Which GPU drives the displays? This PC has three GPUs, and the /dev/dri/cardN
-- numbers are not stable between boots (yesterday the 4080 SUPER was card3,
-- today it is card2), so a hardcoded card number breaks the session: Hyprland
-- finds no GPU, blacks out and drops back to SDDM. The block below picks the
-- card that actually has a monitor plugged into it.
-- NOTE: AQ_DRM_DEVICES is split on ':', so by-path names such as
-- pci-0000:01:00.0-render break it; use the plain card node.
-- ---------------------------------------------------------------------------
local function display_card()
    local handle = io.popen("grep -lx connected /sys/class/drm/card*-*/status 2>/dev/null | sed -n 's|/sys/class/drm/\\(card[0-9]\\)-.*|\\1|p' | sort -u | head -1")
    if not handle then
        return nil
    end
    local out = handle:read("*a")
    handle:close()
    out = (out or ""):gsub("%s+", "")
    if out == "" then
        return nil
    end
    return "/dev/dri/" .. out
end

local gpu = display_card()
if gpu then
    hl.env("AQ_DRM_DEVICES", gpu)
end

-- Records what was picked on this boot. If Hyprland ever blacks out again,
-- read this file first: an empty/missing line means no GPU with a plugged-in
-- monitor was found.
local log = io.open((os.getenv("HOME") or "") .. "/.config/hypr/gpu-detect.log", "w")
if log then
    log:write("detected display GPU: " .. (gpu or "none") .. "\n")
    log:close()
end

-- Hyprland loads this file when it is started without a config, and it prefers
-- it over hyprland.conf. HyDE loads it too, last, as the override layer below.
-- The block keeps the two apart: hyde.lua sets `hyde` on its first line, so it
-- runs only when this file is the entry point and HyDE has not been loaded.
-- Removing it leaves a session with a cursor and nothing else.
if not hyde then
	local share = os.getenv("XDG_DATA_HOME") or (os.getenv("HOME") .. "/.local/share")
	local entry = share .. "/hypr/hyde.lua"
	local handle = io.open(entry, "r")
	if not handle then
		error("HyDE is not installed at " .. entry .. ". Run install.sh -r, or point Hyprland at your own config.")
	end
	handle:close()
	dofile(entry)
end

-- Your Hyprland configuration. HyDE never overwrites this file.
--
-- It loads after HyDE's own binds, so settings here take precedence. Replacing
-- a bind needs more than that: see below. HyDE's defaults live in
-- ~/.local/share/hypr/lua/ and are overwritten on every update, so edits there
-- do not survive.
--
-- Adding a keybind:
--
--     hl.bind("SUPER + SPACE", hl.dsp.exec_cmd(hyde.sh.gamelauncher()), {
--         description = "[Utilities] game launcher",
--     })
--
-- Replacing one of HyDE's: bind the same combination again and yours takes
-- over, but copy its flags across as well. A bind counts as the same one only
-- when its flags match, and `description` is not a flag — miss one and both
-- binds stay live on that combination. Copy the whole options table from
-- ~/.local/share/hypr/lua/key_binds.lua and change only what you need:
--
--     hl.bind("F9", hl.dsp.exec_cmd(hyde.sh.volumecontrol("-o", "m")), {
--         locked = true,
--         description = "[Hardware Controls|Audio] un/mute output",
--     })
--
-- Press SUPER + / to see what is actually loaded, your own binds included.
-- The full reference is KEYBINDINGS.md in the HyDE repository.
--
-- Other Lua files next to this one can be pulled in with require("name").

-- ---------------------------------------------------------------------------
-- Session PATH: HyDE's binds and autostart call `hyde-shell`, which lives in
-- ~/.local/bin. A login through SDDM does not always have that on PATH.
-- ---------------------------------------------------------------------------
do
	local home = os.getenv("HOME") or ""
	local path = os.getenv("PATH") or ""
	if not path:find(home .. "/.local/bin", 1, true) then
		hl.env("PATH", home .. "/.local/bin:" .. path)
	end
end

-- ---------------------------------------------------------------------------
-- App launchers
-- B, C, E and S replace HyDE defaults (browser, editor, explorer, scratchpad
-- toggle). Those defaults carry no flags, so a plain bind overrides them.
-- D, N and R were unbound.
-- ---------------------------------------------------------------------------
hl.bind("SUPER + T", hl.dsp.exec_cmd("konsole"), {
	description = "[Launcher|Apps] terminal emulator",
})
hl.bind("SUPER + B", hl.dsp.exec_cmd("vivaldi-stable"), {
	description = "[Launcher|Apps] Vivaldi",
})
-- discord-gpu lives in ~/.local/bin, which the PATH block above puts on PATH.
hl.bind("SUPER + D", hl.dsp.exec_cmd("discord-gpu"), {
	description = "[Launcher|Apps] Discord",
})
hl.bind("SUPER + C", hl.dsp.exec_cmd("code"), {
	description = "[Launcher|Apps] Code",
})
hl.bind("SUPER + N", hl.dsp.exec_cmd("kate"), {
	description = "[Launcher|Apps] Kate",
})
hl.bind("SUPER + E", hl.dsp.exec_cmd("dolphin"), {
	description = "[Launcher|Apps] Dolphin",
})
hl.bind("SUPER + R", hl.dsp.exec_cmd("pavucontrol"), {
	description = "[Launcher|Apps] Pavucontrol",
})
hl.bind("SUPER + S", hl.dsp.exec_cmd("steam"), {
	description = "[Launcher|Apps] Steam",
})

-- ---------------------------------------------------------------------------
-- Rounded, gap-y, blurred look. HyDE ships these off; they were previously
-- forced off twice in this file, which is why the session looked flat.
--   rounding     - corner radius in px (0 = square)
--   gaps_in/out  - space between windows / between windows and screen edge
--   blur         -- kawase blur behind translucent windows
--   opacity      - 1.0 = solid, lower = see-through (blur only shows if < 1)
-- Revert by changing rounding to 0 and blur.enabled to false.
-- ---------------------------------------------------------------------------
hl.config({
  general = {
    gaps_in = 12,
    gaps_out = 20,
    border_size = 2,
  },
  decoration = {
    rounding = 12,
    active_opacity = 0.95,
    inactive_opacity = 0.90,
    shadow = {
      enabled = true,
      range = 30,
      render_power = 3,
      color = "#000000",
    },
    blur = {
      enabled = true,
      size = 100,
      passes = 4,
      noise = false,
    },
  },
})
hl.window_rule({ name = "lact-opaque", match = { class = "^(io.github.ilya_zlobintsev.LACT)$" }, opaque = true })
hl.bind("ALT + comma", hl.dsp.send_shortcut({ mods = "CTRL SHIFT", key = "M", window = "class:^(discord)$" }), { description = "[Discord] Toggle mute" })
