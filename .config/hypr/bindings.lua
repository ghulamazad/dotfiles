
-- Keybindings. SUPER is the main modifier.

local mainMod = "SUPER"
local home    = os.getenv("HOME") or ""
local scripts = home .. "/.local/scripts"

local terminal = "ghostty"
local fileManager = "nautilus"
local browser = "brave-origin"

-- Call a function on a Quickshell IPC target.
local function qs(target, fn)
    return hl.dsp.exec_cmd("qs ipc call " .. target .. " " .. fn)
end

-------------------------------------------------------------------------------
-- Applications
-------------------------------------------------------------------------------

hl.bind(
    mainMod .. " + Return",
    hl.dsp.exec_cmd(terminal)
)

hl.bind(
    mainMod .. " + SHIFT + F",
    hl.dsp.exec_cmd(fileManager .. " --new-window")
)

hl.bind(
    mainMod .. " + SHIFT + B",
    hl.dsp.exec_cmd(browser)
)

hl.bind(
    mainMod .. " + SHIFT + R",
    hl.dsp.reload_config()
)

-------------------------------------------------------------------------------
-- Quickshell
-------------------------------------------------------------------------------

-- Application launcher.
hl.bind(
    mainMod .. " + Space",
    qs("launcher", "toggle")
)

-- Shell panels from the keyboard (SUPER + ALT + letter). Inside a panel:
-- arrow keys select, Enter acts, Escape closes (hints are shown in the panel).
for key, panel in pairs({ B = "bluetooth", W = "wifi", S = "sound", P = "battery", C = "calendar", Q = "power", H = "history", M = "system", F = "focus" }) do
    hl.bind(mainMod .. " + ALT + " .. key, qs("panel", "toggle " .. panel))
end

-- Focus timer start/pause without opening the panel.
hl.bind(mainMod .. " + ALT + SHIFT + F", qs("focus", "toggle"))

-- Do not disturb: hides normal notifications (critical ones still show).
hl.bind(mainMod .. " + ALT + N", qs("notifications", "toggleDnd"))

-------------------------------------------------------------------------------
-- Window management
-------------------------------------------------------------------------------

-- Close active window.
hl.bind(
    mainMod .. " + W",
    hl.dsp.window.close()
)

-- Toggle floating.
hl.bind(
    mainMod .. " + T",
    hl.dsp.window.float({ action = "toggle" })
)

-- Toggle fullscreen.
hl.bind(
    mainMod .. " + F",
    hl.dsp.window.fullscreen({
        mode = "fullscreen",
        action = "toggle",
    })
)

-- Toggle Dwindle split direction.
hl.bind(
    mainMod .. " + code:51",
    hl.dsp.layout("togglesplit")
)

-------------------------------------------------------------------------------
-- Focus navigation
-------------------------------------------------------------------------------

local directions = {
    left = "l",
    right = "r",
    up = "u",
    down = "d",
}

-- Arrow keys.
for key, direction in pairs(directions) do
    hl.bind(
        mainMod .. " + " .. key,
        hl.dsp.focus({ direction = direction })
    )
end

-- Vim-style navigation.
local vimDirections = {
    H = "l",
    L = "r",
    K = "u",
    J = "d",
}

for key, direction in pairs(vimDirections) do
    hl.bind(
        mainMod .. " + " .. key,
        hl.dsp.focus({ direction = direction })
    )
end

-------------------------------------------------------------------------------
-- Move windows
-------------------------------------------------------------------------------

-- HJKL.
for key, direction in pairs(vimDirections) do
    hl.bind(
        mainMod .. " + SHIFT + " .. key,
        hl.dsp.window.swap({ direction = direction })
    )
end

-- Arrow keys.
for key, direction in pairs(directions) do
    hl.bind(
        mainMod .. " + SHIFT + " .. key,
        hl.dsp.window.swap({ direction = direction })
    )
end

-------------------------------------------------------------------------------
-- Resize windows
-------------------------------------------------------------------------------

-- US keyboard keycodes:
-- code:20 = minus
-- code:21 = equal

hl.bind(
    mainMod .. " + code:20",
    hl.dsp.window.resize({
        x = -100,
        y = 0,
        relative = true,
    })
)

hl.bind(
    mainMod .. " + code:21",
    hl.dsp.window.resize({
        x = 100,
        y = 0,
        relative = true,
    })
)

hl.bind(
    mainMod .. " + SHIFT + code:20",
    hl.dsp.window.resize({
        x = 0,
        y = -100,
        relative = true,
    })
)

hl.bind(
    mainMod .. " + SHIFT + code:21",
    hl.dsp.window.resize({
        x = 0,
        y = 100,
        relative = true,
    })
)

-------------------------------------------------------------------------------
-- ALT + TAB window cycling
-------------------------------------------------------------------------------

-- Both dispatchers must execute for one keypress.
hl.bind("ALT + TAB", function()
    hl.dispatch(hl.dsp.window.cycle_next())

    hl.dispatch(
        hl.dsp.window.alter_zorder({
            mode = "top",
        })
    )
end)

hl.bind("ALT + SHIFT + TAB", function()
    hl.dispatch(
        hl.dsp.window.cycle_next({
            next = false,
        })
    )

    hl.dispatch(
        hl.dsp.window.alter_zorder({
            mode = "top",
        })
    )
end)

-------------------------------------------------------------------------------
-- Workspaces 1-10
-------------------------------------------------------------------------------

for i = 1, 10 do
    local key = "code:" .. tostring(i + 9)

    -- Switch workspace.
    hl.bind(
        mainMod .. " + " .. key,
        hl.dsp.focus({ workspace = i })
    )

    -- Move active window to workspace.
    hl.bind(
        mainMod .. " + SHIFT + " .. key,
        hl.dsp.window.move({ workspace = i })
    )
end

-------------------------------------------------------------------------------
-- Relative workspace navigation
-------------------------------------------------------------------------------

hl.bind(
    mainMod .. " + TAB",
    hl.dsp.focus({ workspace = "m+1" })
)

hl.bind(
    mainMod .. " + SHIFT + TAB",
    hl.dsp.focus({ workspace = "m-1" })
)

hl.bind(
    mainMod .. " + mouse_down",
    hl.dsp.focus({ workspace = "m+1" })
)

hl.bind(
    mainMod .. " + mouse_up",
    hl.dsp.focus({ workspace = "m-1" })
)

-------------------------------------------------------------------------------
-- Mouse window management
-------------------------------------------------------------------------------

hl.bind(
    mainMod .. " + mouse:272",
    hl.dsp.window.drag(),
    { mouse = true }
)

hl.bind(
    mainMod .. " + mouse:273",
    hl.dsp.window.resize(),
    { mouse = true }
)

-------------------------------------------------------------------------------
-- Volume controls
-------------------------------------------------------------------------------

-- wpctl is provided by the PipeWire/WirePlumber audio stack.
-- Keep hardware keys usable while the screen is locked.

hl.bind(
    "XF86AudioRaiseVolume",
    hl.dsp.exec_cmd(
        "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"
    ),
    { locked = true, repeating = true }
)

hl.bind(
    "XF86AudioLowerVolume",
    hl.dsp.exec_cmd(
        "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"
    ),
    { locked = true, repeating = true }
)

hl.bind(
    "XF86AudioMute",
    hl.dsp.exec_cmd(
        "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"
    ),
    { locked = true }
)

hl.bind(
    "XF86AudioMicMute",
    hl.dsp.exec_cmd(
        "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"
    ),
    { locked = true }
)

-------------------------------------------------------------------------------
-- Brightness keys
-------------------------------------------------------------------------------
-- The bar has no brightness control. --min-value keeps the screen from going
-- fully dark.

hl.bind(
    "XF86MonBrightnessUp",
    hl.dsp.exec_cmd("brightnessctl --quiet set 5%+"),
    { locked = true, repeating = true }
)

hl.bind(
    "XF86MonBrightnessDown",
    hl.dsp.exec_cmd("brightnessctl --quiet --min-value=2 set 5%-"),
    { locked = true, repeating = true }
)


-------------------------------------------------------------------------------
-- Screenshots (bin/screenshot.sh: grim + slurp + jq + wl-copy)
-------------------------------------------------------------------------------
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd(scripts .. "/screenshot.sh select"))
hl.bind(mainMod .. " + CTRL + S",  hl.dsp.exec_cmd(scripts .. "/screenshot.sh screen"))
hl.bind(mainMod .. " + ALT + S",   hl.dsp.exec_cmd(scripts .. "/screenshot.sh window"))
hl.bind("Print",         hl.dsp.exec_cmd(scripts .. "/screenshot.sh select"))
hl.bind("SHIFT + Print", hl.dsp.exec_cmd(scripts .. "/screenshot.sh screen"))


-- Small floating windows (floated by the rules in rules.lua).
local function popup(class, cmd)
    return hl.dsp.exec_cmd(terminal .. " --class=com.thesystemsdev." .. class .. " -e " .. cmd)
end

hl.bind(mainMod .. " + N", popup("todo", "nvim $HOME/Alien/todo.md"))   -- todo list
hl.bind(mainMod .. " + SHIFT + T", popup("btop", "btop"))               -- system monitor

-- Power menu on SUPER + Escape.
hl.bind(mainMod .. " + Escape", qs("panel", "toggle power"))

hl.bind(mainMod .. " + SHIFT + M", hl.dsp.exec_cmd("systemsflix"))
