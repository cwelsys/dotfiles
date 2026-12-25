---@diagnostic disable: undefined-global

paneru.setup({
	options = {
		focus_follows_mouse = true,
		focus_follows_mouse_delay = 200,
		mouse_follows_focus = true,
		preset_column_widths = { 0.33, 0.5, 0.75, 1.0 },
		animation_speed = 420.0,
		auto_center = true,
		window_hidden_ratio = 0.0,
		window_resize_cycle = true,
		reap_empty_workspaces = false,
		virtual_workspace_animations = false,
		mouse_resize_modifier = "alt",
		horizontal_mouse_warp = -1,
	},
	padding = {
		top = 0,
		bottom = 0,
		left = 0,
		right = 0,
	},
	swipe = {
		sensitivity = 0.35,
		deceleration = 4.0,
		continuous = false,
		gesture = {
			fingers_count = 3,
			direction = "Reversed",
			vertical = false,
		},
		scroll = {
			modifier = "alt",
			vertical_modifier = "shift",
		},
	},
	decorations = {
		workspace_menu_status = true,
		workspace_popup_status = false,
		active = {
			border = {
				enabled = true,
				color = "#89b4fa",
				width = 1.6,
				opacity = 1.0,
				radius = "auto",
			},
		},
	},
	restore = {
		enabled = true,
		startup_grace_ms = 2000,
		missing_windows = "ignore",
	},
	bindings = {
		["window virtualnum 1"] = "ctrl + alt + shift + cmd - 1",
		["window virtualnum 2"] = "ctrl + alt + shift + cmd - 2",
		["window virtualnum 3"] = "ctrl + alt + shift + cmd - 3",
		["window virtualnum 4"] = "ctrl + alt + shift + cmd - 4",
		["window virtualnum 5"] = "ctrl + alt + shift + cmd - 5",
		["window virtual south"] = "ctrl + alt + shift + cmd - j",
		["window virtual north"] = "ctrl + alt + shift + cmd - k",
		["window virtualmove south"] = "ctrl + alt + shift + cmd - u",
		["window virtualmove north"] = "ctrl + alt + shift + cmd - i",
		["window focus west"] = "ctrl + alt + shift + cmd - h",
		["window focus east"] = "ctrl + alt + shift + cmd - l",
		["window focus north"] = "ctrl + alt + shift + cmd - uparrow",
		["window focus south"] = "ctrl + alt + shift + cmd - downarrow",
		["window focus first"] = "ctrl + alt + shift + cmd - home",
		["window focus last"] = "ctrl + alt + shift + cmd - end",
		["window swap west"] = "ctrl + alt + shift + cmd - a",
		["window swap east"] = "ctrl + alt + shift + cmd - d",
		["window swap north"] = "ctrl + alt + shift + cmd - w",
		["window swap south"] = "ctrl + alt + shift + cmd - s",
		["window stack"] = "ctrl + alt + shift + cmd - leftbracket",
		["window unstack"] = "ctrl + alt + shift + cmd - rightbracket",
		["window center"] = "ctrl + alt + shift + cmd - space",
		["window shrink"] = "ctrl + alt + shift + cmd - minus",
		["window balance"] = "ctrl + alt + shift + cmd - b",
		["window equalize"] = "ctrl + alt + shift + cmd - x",
		["window manage"] = "ctrl + alt + shift + cmd - t",
		["window snap"] = "ctrl + alt + shift + cmd - n",
		["window raise floating"] = "ctrl + alt + shift + cmd - g",
		["mouse nextdisplay"] = "ctrl + cmd - tab",
		["window nextdisplay"] = "ctrl + cmd + shift - tab",
	},
	windows = {
		gaps = {
			title = ".*",
			horizontal_padding = 4,
			vertical_padding = 2,
		},
		pip = {
			title = "Picture.*(in)?.*[Pp]icture",
			floating = true,
		},
		finder = {
			title = ".*",
			bundle_id = "com.apple.finder",
			floating = true,
		},
		messages = {
			title = ".*",
			bundle_id = "com.apple.MobileSMS",
			floating = true,
		},
		kitty = {
			title = ".*",
			bundle_id = "net.kovidgoyal.kitty",
			index = 1,
		},
		zen = {
			title = ".*",
			bundle_id = "app.zen-browser.zen",
			index = 2,
		},
		systemsettings = {
			title = ".*",
			bundle_id = "com.apple.systempreferences",
			floating = true,
		},
	},
})

for _, chord in ipairs({ "ctrl + alt + shift + cmd - return", "ctrl + alt + shift + cmd - f" }) do
	paneru.bind(chord, "window fullwidth")
end
for _, chord in ipairs({ "ctrl + alt + shift + cmd - r", "ctrl + alt + shift + cmd - equal" }) do
	paneru.bind(chord, "window resize")
end

local home_workspaces = {
	["^app%.zen%-browser%.zen$"] = 1,
	["^net%.kovidgoyal%.kitty$"] = 2,
}

local float_secondary_windows = {
	["app.zen-browser.zen"] = true,
}

local function has_older_tiled_sibling(event, ws)
	return ws:find(function(window)
		return window.bundle_id == event.bundle_id
			and window.id < event.window_id
			and window.managed
			and not window.floating
	end) ~= nil
end

local function float_at_opening_size(event, ws)
	local display = ws:display_of(event.window_id)
	if not display then
		return ws:float(event.window_id)
	end
	return ws:float(event.window_id, {
		x = (event.frame.x - display.x) / display.width,
		y = (event.frame.y - display.y) / display.height,
		width = event.frame.width / display.width,
		height = event.frame.height / display.height,
	})
end

local function float_key(bundle_id)
	return "float_app." .. bundle_id
end

paneru.bind("ctrl + alt + shift + cmd - o", function(ws)
	local window = ws:window(ws:focused())
	if not window or not window.bundle_id or window.bundle_id == "" then
		return paneru.flash("No app to remember")
	end
	local key = float_key(window.bundle_id)
	if paneru.state.get(key) then
		paneru.state.set(key, nil)
		paneru.flash("Tiling " .. window.app_name)
		return ws:sink(window.id)
	end
	paneru.state.set(key, true)
	paneru.flash("Always floating " .. window.app_name)
	if not window.floating then
		return ws:float(window.id)
	end
end)

paneru.on("window_spawned", function(event, ws)
	if event.floating or not event.managed then
		return
	end
	local remembered = event.bundle_id and paneru.state.get(float_key(event.bundle_id))
	local secondary = float_secondary_windows[event.bundle_id] and has_older_tiled_sibling(event, ws)
	if remembered or secondary then
		return float_at_opening_size(event, ws)
	end
	for pattern, workspace in pairs(home_workspaces) do
		if event.bundle_id and event.bundle_id:match(pattern) then
			if ws:workspace_of(event.window_id) == workspace then
				return
			end
			return ws:shift(event.window_id, workspace, true)
		end
	end
end)
