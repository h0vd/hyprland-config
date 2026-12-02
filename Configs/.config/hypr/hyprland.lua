hl.env("AQ_DRM_DEVICES", "/dev/dri/display-card") -- added by gpuswap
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

-- Force disable blur and transparency
hl.config({
  decoration = {
    active_opacity = 1.0,
    inactive_opacity = 1.0,
    blur = { enabled = false, new_optimizations = false },
  },
})

-- Force no blur / no transparency
hl.config({
  decoration = {
    active_opacity = 1.0,
    inactive_opacity = 1.0,
    blur = { enabled = false },
  },
})
hl.window_rule({ name = "lact-opaque", match = { class = "^(io.github.ilya_zlobintsev.LACT)$" }, opaque = true })
hl.bind("ALT + comma", hl.dsp.send_shortcut({ mods = "CTRL SHIFT", key = "M", window = "class:^(discord)$" }), { description = "[Discord] Toggle mute" })
