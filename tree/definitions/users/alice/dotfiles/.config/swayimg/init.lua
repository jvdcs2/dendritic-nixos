-- ~/.config/swayimg/init.lua
-- Verified against artemsen/swayimg v5.7 / master (Dec 2026)

local V = swayimg.viewer
local S = swayimg.slideshow
local G = swayimg.gallery

--------------------------------------------------------------------------
-- Helpers
--------------------------------------------------------------------------
local function toggle_info()
	swayimg.text.visible = not swayimg.text.visible
end

local function toggle_fullscreen()
	swayimg.fullscreen = not swayimg.fullscreen
end

local function toggle_antialiasing()
	swayimg.antialiasing = not swayimg.antialiasing
end

-- Pan by a percentage of the window.
local function pan(mode, dx_pct, dy_pct)
	local wnd = swayimg.get_window_size()
	local pos = mode.get_position()
	mode.set_abs_position(pos.x + math.floor(wnd.width * dx_pct / 100), pos.y + math.floor(wnd.height * dy_pct / 100))
end

local function zoom(mode, pct, at_mouse)
	local s = mode.scale
	s = s + s * pct / 100
	if at_mouse then
		local m = swayimg.get_mouse_pos()
		mode.set_abs_scale(s, m.x, m.y)
	else
		mode.set_abs_scale(s)
	end
end

-- Step through animation frames (1-based index), wrapping cleanly across 1..frames
local function step_frame(mode, delta)
	local img = mode.get_image()
	if not img or img.frames <= 1 then
		return
	end
	mode.frame = ((mode.frame - 1 + delta) % img.frames) + 1
end

local scale_cycle = { "optimal", "fit", "fill", "real" }
local scale_idx = 1
local function cycle_scale()
	scale_idx = scale_idx % #scale_cycle + 1
	V.set_fix_scale(scale_cycle[scale_idx])
	swayimg.text.status = "Scale: " .. scale_cycle[scale_idx]
end

-- Remove from image list only
local function skip_file(mode)
	local img = mode.get_image()
	if img then
		swayimg.imagelist.remove(img.path)
	end
end

-- Delete from disk and remove from image list
local function delete_file(mode)
	local img = mode.get_image()
	if not img then
		return
	end
	local ok, err = os.remove(img.path)
	if ok then
		swayimg.imagelist.remove(img.path)
		swayimg.text.status = "File removed: " .. img.path
	else
		swayimg.text.status = "Delete failed: " .. tostring(err)
	end
end

-- Slideshow pause: timeout 0 disarms the timer; reload() re-arms it
local slideshow_time = 3
local slideshow_paused = false
local function toggle_slideshow_pause()
	slideshow_paused = not slideshow_paused
	S.timeout = slideshow_paused and 0 or slideshow_time
	S.reload()
	swayimg.text.status = slideshow_paused and "Paused" or "Resumed"
end

local function thumb_step(delta)
	G.thumb_size = math.max(G.thumb_size + delta, 20)
end

--------------------------------------------------------------------------
-- General
--------------------------------------------------------------------------
swayimg.mode = "viewer"
swayimg.set_window_size(1280, 720)
swayimg.overlay = false
swayimg.decoration = false
swayimg.appid = "swayimg"
swayimg.antialiasing = true
swayimg.exif_orientation = true

-- Keep image fitted whenever the window resizes (tiling, fullscreen, etc.)
swayimg.on_window_resize(function()
	if swayimg.mode == "viewer" then
		V.set_fix_scale("fit")
	elseif swayimg.mode == "slideshow" then
		S.set_fix_scale("fit")
	end
end)

-- Drag-and-drop (v5.7)
swayimg.dnd_button = "MouseRight"
swayimg.on_dnd(function(files)
	swayimg.imagelist.clear()
	swayimg.imagelist.add(files)
	if swayimg.mode == "viewer" then
		V.open_path(files[1])
	end
end)

--------------------------------------------------------------------------
-- Image list
--------------------------------------------------------------------------
swayimg.imagelist.order = "alpha"
swayimg.imagelist.reverse = false
swayimg.imagelist.recursive = false
swayimg.imagelist.adjacent = false
swayimg.imagelist.fsmon = true

--------------------------------------------------------------------------
-- Text overlay
--------------------------------------------------------------------------
swayimg.text.visible = true
swayimg.text.font = "monospace"
swayimg.text.size = 12
swayimg.text.spacing = 0
swayimg.text.padding = 10
swayimg.text.color = 0xffd1d1d1
swayimg.text.shadow = 0xd0000000
swayimg.text.background = 0x00000000
swayimg.text.timeout = 5
swayimg.text.status_timeout = 3

--------------------------------------------------------------------------
-- Viewer
--------------------------------------------------------------------------
V.default_scale = "fit"
V.default_position = "center"
V.drag_button = "MouseLeft"
V.loop = true
V.history = 1
V.preload = 1
V.set_window_background(0xff000000)
V.set_image_chessboard(20, 0xff333333, 0xff4c4c4c)
V.text = {
	topleft = {
		"{name}",
		"{format}",
		"{sizehr} ({size} bytes)",
		"{frame.width}x{frame.height}",
		"{meta.Exif.Photo.DateTimeOriginal}",
		"{meta.Exif.Image.Model}",
	},
	topright = { "{list.index} of {list.total}" },
	bottomleft = {
		"Scale: {scale}",
		"Frame: {frame.index} of {frame.total}",
	},
}

V.on_signal("USR1", function()
	V.reload()
end)
V.on_signal("USR2", function()
	V.open("next")
end)

-- Navigation
V.on_key("Home", function()
	V.open("first")
end)
V.on_key("End", function()
	V.open("last")
end)
V.on_key("Prior", function()
	V.open("prev")
end)
V.on_key("Next", function()
	V.open("next")
end)
V.on_key("space", function()
	V.open("next")
end)
V.on_key("h", function()
	V.open("prev")
end)
V.on_key("l", function()
	V.open("next")
end)
V.on_key("Shift+r", function()
	V.open("random")
end)
V.on_key("d", function()
	V.open("next_dir")
end)
V.on_key("Shift+d", function()
	V.open("prev_dir")
end)

-- Frames / animation
V.on_key("Shift+o", function()
	step_frame(V, -1)
end)
V.on_key("n", function()
	V.animation = not V.animation
end)

-- Modes
V.on_key("o", function()
	swayimg.mode = "gallery"
end)
V.on_key("s", function()
	swayimg.mode = "slideshow"
end)

-- Zoom / scale
V.on_key("k", function()
	zoom(V, 10)
end)
V.on_key("j", function()
	zoom(V, -10)
end)
V.on_key("equal", function()
	zoom(V, 10)
end)
V.on_key("w", function()
	V.set_fix_scale("width")
end)
V.on_key("Shift+w", function()
	V.set_fix_scale("height")
end)
V.on_key("z", function()
	V.set_fix_scale("fit")
end)
V.on_key("Shift+z", function()
	V.set_fix_scale("fill")
end)
V.on_key("0", function()
	V.set_fix_scale("real")
end)
V.on_key("BackSpace", function()
	V.set_fix_scale("optimal")
end)
V.on_key("Alt+s", cycle_scale)

-- Pan
V.on_key({ "Left", "Shift+h" }, function()
	pan(V, 10, 0)
end)
V.on_key({ "Right", "Shift+l" }, function()
	pan(V, -10, 0)
end)
V.on_key({ "Up", "Shift+k" }, function()
	pan(V, 0, 10)
end)
V.on_key({ "Down", "Shift+j" }, function()
	pan(V, 0, -10)
end)

-- Transform
V.on_key("bracketleft", function()
	V.rotate(270)
end)
V.on_key("bracketright", function()
	V.rotate(90)
end)
V.on_key("m", function()
	V.flip_vertical()
end)
V.on_key("Shift+m", function()
	V.flip_horizontal()
end)

-- Misc
V.on_key("f", toggle_fullscreen)
V.on_key("a", toggle_antialiasing)
V.on_key("r", function()
	V.reload()
end)
V.on_key("i", toggle_info)
V.on_key("c", function()
	skip_file(V)
end)
V.on_key("Shift+Delete", function()
	delete_file(V)
end)
V.on_key({ "Escape", "q" }, function()
	swayimg.exit()
end)

-- Mouse buttons
V.on_mouse("MouseSide", function()
	V.open("prev")
end)
V.on_mouse("MouseExtra", function()
	V.open("next")
end)

-- Hi-res scroll (v5.7): vertical < 0 = wheel up, horizontal < 0 = wheel left
V.on_scroll(function(kmods, horizontal, vertical)
	if kmods == "Ctrl" then
		if vertical ~= 0 then
			zoom(V, vertical < 0 and 10 or -10, true)
		end
	elseif kmods == "Shift" then
		if vertical ~= 0 then
			V.open(vertical < 0 and "prev" or "next")
		end
	elseif kmods == "Alt" then
		if vertical ~= 0 then
			step_frame(V, vertical < 0 and -1 or 1)
		end
	else
		if vertical ~= 0 then
			pan(V, 0, vertical < 0 and 5 or -5)
		end
		if horizontal ~= 0 then
			pan(V, horizontal < 0 and 5 or -5, 0)
		end
	end
end)

--------------------------------------------------------------------------
-- Slideshow
--------------------------------------------------------------------------
S.timeout = slideshow_time
S.default_scale = "fit"
S.default_position = "center"
S.set_window_background("auto")
S.set_image_background(0xff121212)
S.text = { bottomright = { "{dir}" } }

S.on_key("Home", function()
	S.open("first")
end)
S.on_key("End", function()
	S.open("last")
end)
S.on_key("h", function()
	S.open("prev")
end)
S.on_key("l", function()
	S.open("next")
end)
S.on_key("Shift+r", function()
	S.open("random")
end)
S.on_key("d", function()
	S.open("next_dir")
end)
S.on_key("Shift+d", function()
	S.open("prev_dir")
end)
S.on_key("space", toggle_slideshow_pause)
S.on_key("i", toggle_info)
S.on_key("f", toggle_fullscreen)
S.on_key("Return", function()
	swayimg.mode = "viewer"
end)
S.on_key({ "Escape", "q" }, function()
	swayimg.exit()
end)

--------------------------------------------------------------------------
-- Gallery
--------------------------------------------------------------------------
G.thumb_size = 200
G.cache = 100
G.preload = false
G.pstore = false
G.aspect = "fill"
G.window_color = 0xff121212
G.unselected_color = 0xff202020
G.selected_color = 0xff404040
G.border_color = 0xff000000
G.text = {
	topright = { "{list.index} of {list.total}" },
	bottomright = { "{name}" },
}

G.on_key("Home", function()
	G.select("first")
end)
G.on_key("End", function()
	G.select("last")
end)
G.on_key({ "Left", "h" }, function()
	G.select("left")
end)
G.on_key({ "Right", "l" }, function()
	G.select("right")
end)
G.on_key({ "Up", "k" }, function()
	G.select("up")
end)
G.on_key({ "Down", "j" }, function()
	G.select("down")
end)
G.on_key("Prior", function()
	G.select("pgup")
end)
G.on_key("Next", function()
	G.select("pgdown")
end)
G.on_key("c", function()
	skip_file(G)
end)
G.on_key("s", function()
	swayimg.mode = "slideshow"
end)
G.on_key("f", toggle_fullscreen)
G.on_key({ "Return", "o" }, function()
	swayimg.mode = "viewer"
end)
G.on_key("a", toggle_antialiasing)
G.on_key("r", function()
	G.reload()
end)
G.on_key("i", toggle_info)
G.on_key({ "equal", "plus" }, function()
	thumb_step(20)
end)
G.on_key("minus", function()
	thumb_step(-20)
end)
G.on_key("Shift+Delete", function()
	delete_file(G)
end)
G.on_key({ "Escape", "q" }, function()
	swayimg.exit()
end)

G.on_mouse("MouseLeft", function()
	swayimg.mode = "viewer"
end)

G.on_scroll(function(kmods, horizontal, vertical)
	if kmods == "Ctrl" then
		if vertical ~= 0 then
			thumb_step(vertical < 0 and 20 or -20)
		end
	else
		if vertical ~= 0 then
			G.select(vertical < 0 and "up" or "down")
		end
		if horizontal ~= 0 then
			G.select(horizontal < 0 and "left" or "right")
		end
	end
end)
