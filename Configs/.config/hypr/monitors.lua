-- Monitor setup. HyDE auto-loads this file (hyde.lua: check_require("monitors")).
--
-- Nothing here is hard-coded to a machine: the wildcard rule (empty output)
-- matches every monitor that has no explicit rule, at its preferred mode with
-- automatic position and scale. Add explicit rules above it for a specific
-- monitor, e.g.
--
--     hl.monitor({
--         output = "desc:HKC OVERSEAS LIMITED 24E4 0000000000001",
--         mode = "1920x1080@165.0",
--         position = "0x0",
--         scale = 1.0,
--         vrr = 0,
--     })
--
-- Find the output name/description with `hyprctl monitors all`, or let
-- nwg-displays rewrite this file (it writes both monitors.lua and monitors.conf).

hl.monitor({
    output = "",
    mode = "preferred",
    position = "auto",
    scale = "auto",
})
