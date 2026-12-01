-- Keyboard shortcuts
local v = require("lua.vars")
local mod = v.mod

-- Caelestia groups workspaces in tens and keeps the position
-- when switching group (e.g. 21 → 31). The same logic, without wsaction.fish.
local function activeWorkspaceId()
	local workspace = hl.get_active_workspace()
	local id = workspace and workspace.id
	return id and id > 0 and id or 1
end

local function bindWorkspaceGroup(key, index, action)
	hl.bind(key, function()
		local id = activeWorkspaceId()
		local slot = (id - 1) % 10 + 1
		local target
		if action == "switch-group" or action == "move-group" then
			target = (index - 1) * 10 + slot
		else
			target = math.floor((id - 1) / 10) * 10 + index
		end

		if action == "move-current-group" or action == "move-group" then
			hl.dispatch(hl.dsp.window.move({ workspace = target }))
		else
			hl.dispatch(hl.dsp.focus({ workspace = target }))
		end
	end)
end

-- Apps and shell
hl.bind(mod .. " + Return", v.app(v.terminal))
hl.bind(mod .. " + Space", hl.dsp.global("salchipapa:launcher"))
hl.bind(mod .. " + T", hl.dsp.global("salchipapa:themes"))
hl.bind(mod .. " + N", hl.dsp.global("salchipapa:control")) -- control center (in the island)
hl.bind(mod .. " + ALT + P", hl.dsp.global("salchipapa:power")) -- power menu (in the island)
hl.bind(mod .. " + I", hl.dsp.global("salchipapa:settings")) -- settings panel
hl.bind(mod .. " + A", hl.dsp.global("salchipapa:music")) -- music panel (lyrics, visualizer)
hl.bind(mod .. " + SHIFT + R", hl.dsp.exec_cmd(v.scripts .. "/restart-shell.sh")) -- restart the shell (Quickshell)
hl.bind(mod .. " + B", v.app(v.browser))
hl.bind(mod .. " + E", v.app(v.fileManager))
hl.bind(mod .. " + Q", hl.dsp.window.close())
hl.bind(mod .. " + SHIFT + Q", hl.dsp.exit())

-- Window state
hl.bind(mod .. " + ALT + Space", hl.dsp.window.float({ action = "toggle" })) -- float (like in caelestia)
hl.bind(mod .. " + V", hl.dsp.global("salchipapa:clipboard")) -- clipboard history (in the island)
hl.bind(mod .. " + period", hl.dsp.global("salchipapa:emoji")) -- emoji picker (in the island)
hl.bind(mod .. " + SHIFT + Escape", hl.dsp.global("salchipapa:perf")) -- performance: CPU, GPU, RAM, disks (in the island)
hl.bind(mod .. " + slash", hl.dsp.global("salchipapa:binds")) -- keybind glossary (in the island)
hl.bind(mod .. " + F", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
hl.bind(mod .. " + P", hl.dsp.window.pseudo())
hl.bind(mod .. " + J", hl.dsp.layout("togglesplit"))

-- Focus (arrows and vim)
hl.bind(mod .. " + left", hl.dsp.focus({ direction = "left" }))
hl.bind(mod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mod .. " + up", hl.dsp.focus({ direction = "up" }))
hl.bind(mod .. " + down", hl.dsp.focus({ direction = "down" }))
hl.bind(mod .. " + h", hl.dsp.focus({ direction = "left" }))
hl.bind(mod .. " + l", hl.dsp.focus({ direction = "right" }))
hl.bind(mod .. " + k", hl.dsp.focus({ direction = "up" }))
hl.bind(mod .. " + semicolon", hl.dsp.focus({ direction = "down" }))

-- Move window
hl.bind(mod .. " + SHIFT + left", hl.dsp.window.move({ direction = "l" }))
hl.bind(mod .. " + SHIFT + right", hl.dsp.window.move({ direction = "r" }))
hl.bind(mod .. " + SHIFT + up", hl.dsp.window.move({ direction = "u" }))
hl.bind(mod .. " + SHIFT + down", hl.dsp.window.move({ direction = "d" }))
hl.bind(mod .. " + SHIFT + h", hl.dsp.window.move({ direction = "l" }))
hl.bind(mod .. " + SHIFT + l", hl.dsp.window.move({ direction = "r" }))
hl.bind(mod .. " + SHIFT + k", hl.dsp.window.move({ direction = "u" }))
hl.bind(mod .. " + SHIFT + j", hl.dsp.window.move({ direction = "d" }))

-- Workspaces 1..10 (Super+Shift+number moves to that exact ID)
for i = 1, 10 do
	local key = i % 10 -- 10 -> key 0
	hl.bind(mod .. " + " .. key, hl.dsp.focus({ workspace = i }))
	hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
	-- Super+Alt+number: move to that number within the current group of ten.
	bindWorkspaceGroup(mod .. " + ALT + " .. key, i, "move-current-group")
	-- Ctrl+Super+number: switch group keeping the last digit.
	bindWorkspaceGroup("CTRL + " .. mod .. " + " .. key, i, "switch-group")
	-- Ctrl+Super+Alt+number: move the window to that group, same last digit.
	bindWorkspaceGroup("CTRL + " .. mod .. " + ALT + " .. key, i, "move-group")
end

-- Previous/next workspace and jumps between groups of ten
hl.bind("CTRL + " .. mod .. " + left", hl.dsp.focus({ workspace = "-1" }), { repeating = true })
hl.bind("CTRL + " .. mod .. " + right", hl.dsp.focus({ workspace = "+1" }), { repeating = true })
hl.bind(mod .. " + Page_Up", hl.dsp.focus({ workspace = "-1" }), { repeating = true })
hl.bind(mod .. " + Page_Down", hl.dsp.focus({ workspace = "+1" }), { repeating = true })
hl.bind("CTRL + " .. mod .. " + mouse_down", hl.dsp.focus({ workspace = "-10" }))
hl.bind("CTRL + " .. mod .. " + mouse_up", hl.dsp.focus({ workspace = "+10" }))

-- Move window to the previous/next workspace
hl.bind(mod .. " + ALT + Page_Up", hl.dsp.window.move({ workspace = "-1" }), { repeating = true })
hl.bind(mod .. " + ALT + Page_Down", hl.dsp.window.move({ workspace = "+1" }), { repeating = true })
hl.bind("CTRL + " .. mod .. " + SHIFT + h", hl.dsp.window.move({ workspace = "-1" }), { repeating = true })
hl.bind("CTRL + " .. mod .. " + SHIFT + l", hl.dsp.window.move({ workspace = "+1" }), { repeating = true })
hl.bind(mod .. " + ALT + mouse_down", hl.dsp.window.move({ workspace = "-1" }))
hl.bind(mod .. " + ALT + mouse_up", hl.dsp.window.move({ workspace = "+1" }))

-- Move the window to the scratchpad and back to the visible workspace
hl.bind("CTRL + " .. mod .. " + SHIFT + k", hl.dsp.window.move({ workspace = "special:agents" }))
hl.bind("CTRL + " .. mod .. " + SHIFT + j", hl.dsp.window.move({ workspace = "e+0" }))

-- Scratchpad for agents
hl.bind(mod .. " + S", hl.dsp.workspace.toggle_special("agents"))
hl.bind(mod .. " + ALT + S", hl.dsp.window.move({ workspace = "special:agents" }))

-- Games workspace (games go there on their own, see windowrules.lua)
hl.bind(mod .. " + G", hl.dsp.focus({ workspace = "name:games" }))
hl.bind(mod .. " + SHIFT + G", hl.dsp.window.move({ workspace = "name:games" }))

-- Window groups (tabs)
hl.bind("ALT + Tab", hl.dsp.window.cycle_next(), { repeating = true })
hl.bind("SHIFT + ALT + Tab", hl.dsp.window.cycle_next({ next = false }), { repeating = true })
hl.bind("CTRL + ALT + Tab", hl.dsp.group.next(), { repeating = true })
hl.bind("CTRL + SHIFT + ALT + Tab", hl.dsp.group.prev(), { repeating = true })
hl.bind(mod .. " + Comma", hl.dsp.group.toggle())
hl.bind(mod .. " + SHIFT + Comma", hl.dsp.group.lock({ action = "toggle" }))
hl.bind(mod .. " + U", hl.dsp.window.move({ out_of_group = true }))

-- Move focus/window between monitors
hl.bind("CTRL + " .. mod .. " + h", hl.dsp.focus({ monitor = "l" }))
hl.bind("CTRL + " .. mod .. " + l", hl.dsp.focus({ monitor = "r" }))
hl.bind("CTRL + ALT + " .. mod .. " + h", hl.dsp.window.move({ monitor = "l" }))
hl.bind("CTRL + ALT + " .. mod .. " + l", hl.dsp.window.move({ monitor = "r" }))

-- Resize and center windows
hl.bind(mod .. " + MINUS", hl.dsp.window.resize({ x = -10, y = 0, relative = true }), { repeating = true })
hl.bind(mod .. " + EQUAL", hl.dsp.window.resize({ x = 10, y = 0, relative = true }), { repeating = true })
hl.bind(mod .. " + SHIFT + MINUS", hl.dsp.window.resize({ x = 0, y = -10, relative = true }), { repeating = true })
hl.bind(mod .. " + SHIFT + EQUAL", hl.dsp.window.resize({ x = 0, y = 10, relative = true }), { repeating = true })
hl.bind(mod .. " + ALT + h", hl.dsp.window.resize({ x = -10, y = 0, relative = true }), { repeating = true })
hl.bind(mod .. " + ALT + l", hl.dsp.window.resize({ x = 10, y = 0, relative = true }), { repeating = true })
hl.bind(mod .. " + ALT + k", hl.dsp.window.resize({ x = 0, y = -10, relative = true }), { repeating = true })
hl.bind(mod .. " + ALT + j", hl.dsp.window.resize({ x = 0, y = 10, relative = true }), { repeating = true })
hl.bind("CTRL + " .. mod .. " + BACKSLASH", hl.dsp.window.center())

-- Mouse drag/resize also with keys, like in Caelestia
hl.bind(mod .. " + z", hl.dsp.window.drag(), { mouse = true })
hl.bind(mod .. " + x", hl.dsp.window.resize(), { mouse = true })

-- Scratchpad apps (like caelestia): launch the app if it is not running, or toggle its special
hl.bind(mod .. " + M", hl.dsp.exec_cmd(v.scratch .. " music 'Spotify|spotify' spotify")) -- music (Spotify)
hl.bind(mod .. " + D", hl.dsp.exec_cmd(v.scratch .. " comms 'vesktop|discord' vesktop")) -- chat (vesktop)
hl.bind("CTRL + SHIFT + Escape", hl.dsp.exec_cmd(v.scratch .. " sysmon btop 'foot --class btop -e btop'")) -- system monitor (btop)

-- Apps and utilities
hl.bind(mod .. " + C", v.app("code")) -- editor (VS Code)
hl.bind(mod .. " + SHIFT + C", hl.dsp.exec_cmd("hyprpicker -a")) -- color picker
hl.bind(mod .. " + BackSpace", hl.dsp.exec_cmd(v.scripts .. "/lock-screen.sh")) -- lock
hl.bind(mod .. " + W", hl.dsp.global("salchipapa:wallpaper")) -- wallpaper picker (in the island)

-- Scroll over the desktop
hl.bind(mod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

-- Mouse: move/resize
hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Screenshots (caelestia style)
hl.bind("Print", hl.dsp.exec_cmd(v.screenshot .. " screen"))
hl.bind(mod .. " + SHIFT + S", hl.dsp.global("salchipapa:screenshot"))
hl.bind(mod .. " + SHIFT + ALT + S", hl.dsp.exec_cmd(v.screenshot .. " region"))

-- Volume / microphone
hl.bind(
	"XF86AudioRaiseVolume",
	hl.dsp.exec_cmd("wpctl set-volume -l 1.5 @DEFAULT_AUDIO_SINK@ 5%+"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86AudioLowerVolume",
	hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),
	{ locked = true, repeating = true }
)
-- Screen recording (scripts/record.sh): the same key stops it; the island shows the time
hl.bind(mod .. " + ALT + R", hl.dsp.exec_cmd(v.scripts .. "/record.sh screen sound")) -- monitor + sound
hl.bind("CTRL + ALT + R", hl.dsp.exec_cmd(v.scripts .. "/record.sh screen nosound")) -- monitor, no sound
hl.bind(mod .. " + SHIFT + ALT + R", hl.dsp.exec_cmd(v.scripts .. "/record.sh region sound")) -- region + sound
hl.bind(mod .. " + SHIFT + ALT + P", hl.dsp.exec_cmd(v.scripts .. "/record.sh pause")) -- pause/resume

-- Media (through MPRIS in the shell; no playerctl needed)
for _, k in ipairs({ "XF86AudioPlay", "XF86AudioPause" }) do
	hl.bind(k, hl.dsp.global("salchipapa:mediaToggle"), { locked = true })
end
hl.bind("XF86AudioNext", hl.dsp.global("salchipapa:mediaNext"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.global("salchipapa:mediaPrev"), { locked = true })
hl.bind("XF86AudioStop", hl.dsp.global("salchipapa:mediaStop"), { locked = true })
hl.bind("CTRL + " .. mod .. " + Space", hl.dsp.global("salchipapa:mediaToggle"))
hl.bind("CTRL + " .. mod .. " + EQUAL", hl.dsp.global("salchipapa:mediaNext"))
hl.bind("CTRL + " .. mod .. " + MINUS", hl.dsp.global("salchipapa:mediaPrev"))

-- Shortcuts taken from caelestia
hl.bind(mod .. " + SHIFT + Return", v.app(v.terminal .. " -e herdr")) -- terminal with herdr
hl.bind(mod .. " + ALT + E", v.app("thunar"))
hl.bind("CTRL + ALT + Escape", v.app("qps")) -- processes
hl.bind("CTRL + ALT + V", v.app("pavucontrol"))
hl.bind(mod .. " + SHIFT + M", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"))
hl.bind("CTRL + ALT + C", hl.dsp.global("salchipapa:clearNotifs")) -- clear notifications
hl.bind("CTRL + ALT + Delete", hl.dsp.global("salchipapa:power")) -- power menu (like Super+Alt+P)
hl.bind(mod .. " + ALT + F", hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" })) -- maximize (with borders)
hl.bind(mod .. " + SHIFT + P", hl.dsp.window.pin({ action = "toggle" })) -- pin on every workspace (floating windows)
hl.bind(mod .. " + ALT + SHIFT + K", hl.dsp.global("salchipapa:keys")) -- show pressed keys in the island (Super+Alt+K already resizes)
hl.bind(mod .. " + ALT + I", v.app(v.terminal .. " --working-directory=$HOME -e fish -i -c opencode")) -- opencode
-- Alternative paste: types the last copied text (for fields that block pasting)
hl.bind("CTRL + SHIFT + ALT + V", hl.dsp.exec_cmd("sleep 0.5; wtype -- \"$(cliphist list | head -1 | cliphist decode)\""))

-- Touchpad key (keycode 199 = XF86TouchpadToggle): the shell toggles it and saves the state
hl.bind("XF86TouchpadToggle", hl.dsp.global("salchipapa:touchpad"), { locked = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { locked = true })

-- Brightness
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl set 5%+"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl set 5%-"), { locked = true, repeating = true })
