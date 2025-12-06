local boot_sequence = require("boot-sequence")
local gui = {
	app_names = {
		"candy_clicker",
		"yule_log",
		"dear_santa",
		"santa_tracker",
		"flapster"
	},
	player_state = {}
}

-------------------------------------------------------------------------- Main interface

function gui.create_phone(player, location)
	if player.gui.screen.snos_phone then return end
	local snos_phone = player.gui.screen.add{type="frame", name="snos_phone", direction="vertical", caption={"label-name.snos-phone"}, style="snos_phone"}
	snos_phone.location = location and {location.x-40, location.y-72} or {80, 80}

	player.set_shortcut_toggled("open-snos", true)
	-- TODO: If phone has been open within the last minute, skip the boot sequence
	gui.start_boot_sequence(player)
end

function gui.close_phone(player)
	if player.gui.screen.snos_phone then
		player.gui.screen.snos_phone.destroy()
		player.set_shortcut_toggled("open-snos", false)
	end
end

function gui.play_phone_sound(player, sound_path)
	player.play_sound{path=sound_path}
	player.surface.play_sound{path=sound_path, position=player.position, volume_modifier=0.2, override_sound_type="game-effect"}
end

-------------------------------------------------------------------------- Boot sequence

function gui.start_boot_sequence(player)
	local snos_phone = player.gui.screen.snos_phone
	if not snos_phone then return end

	gui.player_state[player.index] = {
		boot_frame = 1,
		next_frame_ticks = boot_sequence.frametimes[1]
	}
	
	snos_phone.clear()
	local boot_screen = snos_phone.add{type="frame", name="boot_screen", direction="vertical", style="snos_background"}
	local boot_logo = boot_screen.add{type="sprite", name="boot_logo", sprite="snos_logo", style="snos_logo"}
	boot_logo.style.size = 80
	boot_logo.style.left_padding = 28
	local progress_bar = boot_screen.add{type="progressbar", name="progress_bar", value=0, style="snos_progress_bar"}
	progress_bar.style.width = 120
	progress_bar.style.height = 8
	gui.update_boot_state(player)
	
	player.play_sound{path="snos_bootup", position=player.position}
end

function gui.update_boot_state(player)
	local snos_phone = player.gui.screen.snos_phone
	if not snos_phone then return end
	local boot_frame = gui.player_state[player.index].boot_frame
	local frame_color = boot_sequence.color_sequence[boot_frame]

	-- Tint can't be set at runtime? So instead we create a bunch of styles for the different colors
	local boot_screen = snos_phone.boot_screen
	boot_screen.style = "snos_background_"..frame_color
	-- Same story, but change the sprite to match the color
	local boot_logo = boot_screen.boot_logo
	boot_logo.sprite = "snos_logo_"..frame_color

	-- The progress bar CAN be recolored, so that's nice and easy :)
	local progress_bar = boot_screen.progress_bar
	progress_bar.style.color = boot_sequence.foreground_colors[frame_color]
	progress_bar.value = boot_sequence.progress[boot_frame]

	if boot_frame == boot_sequence.sound_frame then
		gui.play_phone_sound(player, "snos_logo")
	end
end

function gui.tick_boot_sequence(player)
	local player_state = gui.player_state[player.index]
	player_state.next_frame_ticks = player_state.next_frame_ticks - 1
	if player_state.next_frame_ticks == 0 then
		player_state.boot_frame = player_state.boot_frame + 1
		if player_state.boot_frame > boot_sequence.last_frame then
			player_state.boot_frame = nil
			player_state.next_frame_ticks = nil
			gui.on_phone_loaded(player)
		else
			player_state.next_frame_ticks = boot_sequence.frametimes[player_state.boot_frame]
			gui.update_boot_state(player)
		end
	end
end

-------------------------------------------------------------------------- Main phone

function gui.get_time_caption(player)
	local surface_time = player.surface.daytime
	local surface_hour = math.floor(24*surface_time)
	local surface_minute = math.floor(60*24*(surface_time-surface_hour/24))
	local htext = (surface_hour < 10) and "0"..tostring(surface_hour) or tostring(surface_hour)
	local mtext = (surface_minute < 10) and "0"..tostring(surface_minute) or tostring(surface_minute)

	return {"label-name.phone-time", htext, mtext}
end

function gui.on_phone_loaded(player)
	local snos_phone = player.gui.screen.snos_phone
	if not snos_phone then return end
	snos_phone.clear()
	local status_bar = snos_phone.add{type="frame", name="status_bar", direction="horizontal", style="snos_black"}
	status_bar.style.width = 160
	status_bar.style.height = 16
	status_bar.style.horizontal_align = "center"
	
	local status_left = status_bar.add{type="flow", name="status_left", direction="horizontal"}
	status_left.style.horizontal_align = "left"
	status_left.style.vertical_align = "center"
	status_left.style.width = 120 -- this is pretty hacky, w/e
	status_left.style.height = 16
	local status_time = status_left.add{type="label", name="status_time", caption=gui.get_time_caption(player), style="snos_status_text"}
	status_time.style.single_line = true
	
	local status_right = status_bar.add{type="flow", name="status_right", direction="horizontal"}
	status_right.style.horizontal_align = "right"
	status_right.style.vertical_align = "center"
	status_left.style.width = 120 -- this is pretty hacky, w/e
	status_left.style.height = 16
	local signal_icon = status_right.add{type="sprite", name="signal_icon", sprite="snos_signal_0"}
	signal_icon.style.size = 16

	-- Empty app content to start, populated by whichever app is open
	local app_content = snos_phone.add{type="frame", name="app_content", direction="vertical", style="snos_background"}

	-- Navigation bar
	local nav_bar = snos_phone.add{type="frame", name="nav_bar", direction="horizontal", style="snos_black"}
	nav_bar.style.horizontal_align = "center"
	nav_bar.style.vertical_align = "center"
	nav_bar.style.width = 160
	nav_bar.style.height = 24
	local home_button = nav_bar.add{type="sprite-button", name="home_button"}
	home_button.style.size = 16
	gui.open_home(player)
end

function gui.open_home(player)
	local app_content = player.gui.screen.snos_phone.app_content
	app_content.clear()
	local home_app = app_content.add{type="frame", name="home_app", style="snos_background"}
	home_app.style.height = 240
	home_app.style.top_padding = 12
	home_app.style.horizontal_align = "center"
	local icon_grid = home_app.add{type="table", name="icon_grid", column_count=3}
	for _,app_name in pairs(gui.app_names) do
		local app_icon = icon_grid.add{type="sprite-button", name=app_name.."_button", style="app_button"}
		app_icon.style.size = 48
	end
end

-------------------------------------------------------------------------- Candy clicker

function gui.open_candy_clicker(player)
	local app_content = player.gui.screen.snos_phone.app_content
	app_content.clear()
	local candy_clicker = app_content.add{type="frame", name="candy_app", direction="vertical"}
	local candy_label = candy_clicker.add{type="label", name="candy_label", caption={"label-name.candy", 0}}
	local candy_button = candy_clicker.add{type="button", name="candy_button", caption={"button-name.candy"}}
end

local function on_player_joined_game(event)
	if not storage.candy[event.player_index] then
		storage.candy[event.player_index] = 0
	end
	local player = game.get_player(event.player_index)
	-- gui.create_phone(player)
	-- gui.start_bootup_sequence(player)
	-- gui.on_phone_loaded(player)
	-- gui.open_home(player)
end

local function on_gui_click(event)
	local player = game.get_player(event.player_index)
	local snos_phone = player.gui.screen.snos_phone
	
	local nav_bar = snos_phone.nav_bar
	if nav_bar and event.element == nav_bar.home_button then
		gui.open_home(player)
		gui.play_phone_sound(player, "utility/gui_click")
		return
	end
	
	-- App interactions
	if not snos_phone.app_content then return end
	local candy_clicker = snos_phone.app_content.candy_clicker
	if candy_clicker then
		if event.element == candy_clicker.candy_button then
			storage.candy[event.player_index] = storage.candy[event.player_index] + 1
			candy_clicker.candy_label.caption = {"label-name.candy", storage.candy[event.player_index]}
			gui.play_phone_sound(player, "utility/gui_click")
			return
		end
	end
end

local function on_init()
	storage.candy = {}
end

local function on_tick(event)
	for _,player in pairs(game.players) do
		local snos_phone = player.gui.screen.snos_phone
		if snos_phone then
			if snos_phone.boot_screen then
				gui.tick_boot_sequence(player)
				goto continue
			end
			if snos_phone.status_bar then
				snos_phone.status_bar.status_left.status_time.caption = gui.get_time_caption(player)
			end
		end
		::continue::
	end
end

local function on_open_snos_input(event)
	local player = game.get_player(event.player_index)
	assert(player)
	if player.is_shortcut_toggled("open-snos") then
		gui.close_phone(player)
	else
		gui.create_phone(player, event.cursor_display_location)
	end
end

local function on_lua_shortcut(event)
	if event.prototype_name == "open-snos" then
		local player = game.get_player(event.player_index)
		assert(player)
		if player.is_shortcut_toggled("open-snos") then
			gui.close_phone(player)
		else
			gui.create_phone(player)
		end
	end
end

script.on_init(on_init)
script.on_event(defines.events.on_tick, on_tick)
script.on_event(defines.events.on_player_joined_game, on_player_joined_game)
script.on_event(defines.events.on_gui_click, on_gui_click)
script.on_event("open-snos", on_open_snos_input)
script.on_event(defines.events.on_lua_shortcut, on_lua_shortcut)
