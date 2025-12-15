local snos_util = require("scripts.snos-util")

local app_names = require("app-names")
local boot_sequence = require("boot-sequence")
local gui = {
	cc3k = require("scripts.app.cc3k"),
	elfazon = require("scripts.app.elfazon"),
	-- updeer = require("scripts.app.updeer"),
	yulog = require("scripts.app.yulog"),
	app_load_ticks = 20,
	boot_cache_ticks = 9001,
}

-------------------------------------------------------------------------- Main interface

function gui.create_phone(player, location)
	if player.gui.screen.snos_phone then return end
	local snos_phone = player.gui.screen.add{type="frame", name="snos_phone", direction="vertical", caption={"snos-label.snos-phone"}, style="snos_phone"}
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

-------------------------------------------------------------------------- Boot sequence

function gui.start_boot_sequence(player)
	local snos_phone = player.gui.screen.snos_phone
	if not snos_phone then return end
	
	storage.snos[player.index] = {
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
	local boot_frame = storage.snos[player.index].boot_frame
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
		snos_util.play_phone_sound(player, "snos_logo")
	end
end

function gui.tick_boot_sequence(player, tick)
	local player_storage = storage.snos[player.index]
	player_storage.next_frame_ticks = player_storage.next_frame_ticks - 1
	if player_storage.next_frame_ticks == 0 then
		player_storage.boot_frame = player_storage.boot_frame + 1
		if player_storage.boot_frame > boot_sequence.last_frame then
			player_storage.boot_frame = nil
			player_storage.next_frame_ticks = nil
			storage.last_boot_tick[player.index] = tick
			gui.on_phone_loaded(player)
		else
			local recently_booted = (tick - storage.last_boot_tick[player.index]) < gui.boot_cache_ticks
			player_storage.next_frame_ticks = recently_booted and 1 or boot_sequence.frametimes[player_storage.boot_frame]
			gui.update_boot_state(player)
		end
	end
end

-------------------------------------------------------------------------- App load sequence

function gui.start_app_load_sequence(player)
	local snos_phone = player.gui.screen.snos_phone
	if not snos_phone then return end
	snos_phone.app_content.clear()

	local player_storage = storage.snos[player.index]
	player_storage.load_ticks = gui.app_load_ticks

	local app_load_screen = snos_phone.app_content.add{type="frame", name="app_load_screen", direction="vertical", style="snos_background"}
	local app_load_label = app_load_screen.add{type="label", name="app_load_label", style="snos_status_label", caption={"snos-label.loading-app", app_names[player_storage.app_to_load] or "MISSINGNO"}}
end

function gui.tick_app_load_sequence(player)
	local snos_phone = player.gui.screen.snos_phone
	if not snos_phone then return end
	local app_load_screen = snos_phone.app_content.app_load_screen

	local player_storage = storage.snos[player.index]
	player_storage.load_ticks = player_storage.load_ticks - 1
	if player_storage.load_ticks == 0 then
		local app_scripts = gui[player_storage.app_to_load]
		if app_scripts ~= nil then
			player_storage.loaded_app = player_storage.app_to_load
			player_storage.app_to_load = nil
			app_load_screen.destroy()
			app_scripts.open_app(player)
		else
			app_load_screen.style = "snos_error_background"
			local app_load_label = app_load_screen.app_load_label
			app_load_label.caption = "ERROR!"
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

	return {"snos-label.phone-time", htext, mtext}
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
	status_left.style.width = 80
	status_left.style.height = 16
	local status_time = status_left.add{type="label", name="status_time", caption=gui.get_time_caption(player), style="snos_status_label"}
	status_time.style.single_line = true

	local status_right = status_bar.add{type="flow", name="status_right", direction="horizontal"}
	status_right.style.horizontal_align = "right"
	status_right.style.vertical_align = "center"
	status_right.style.width = 80
	status_right.style.height = 16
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

	storage.snos[player.index] = {}

	local home_app = app_content.add{type="scroll-pane", name="home_app", style="snos_home_background", horizontal_scroll_policy="never"}
	home_app.style.horizontal_align = "center"
	local icon_grid = home_app.add{type="table", name="icon_grid", column_count=3, style="snos_home_grid"}
	icon_grid.style.horizontal_align = "center"
	for app_name,_ in pairs(app_names) do
		local app_flow = icon_grid.add{type="flow", name=app_name.."_flow", direction="vertical"}
		app_flow.style.width = 48
		app_flow.style.height = 64
		app_flow.style.padding = 0
		app_flow.style.vertical_spacing = 0
		app_flow.style.horizontal_align = "center"
		app_flow.style.horizontally_stretchable = true
		app_flow.style.vertically_stretchable = true
		local app_button = app_flow.add{type="sprite-button", name=app_name.."_button", style="snos_home_app_button"}
		app_button.sprite = app_name.."_icon"
		app_button.clicked_sprite = app_name.."_clicked"
		-- app_icon.style.width = 48
		-- app_icon.style.horizontally_stretchable = true
		-- app_icon.style.vertically_stretchable = true
		app_button.style.horizontal_align = "center"
		local app_label = app_flow.add{type="label", name=app_name.."_label", caption=app_name, style="snos_app_label"}
		app_label.style.width = 48
		app_label.style.height = 16
		app_label.style.vertical_align = "top"
		app_label.style.horizontal_align = "center"
	end
end

-------------------------------------------------------------------------- Events

local function on_player_joined_game(event)
	if not storage.cookies[event.player_index] then
		storage.cookies[event.player_index] = 0
		-- Give players 5 seconds of quick boot
		storage.last_boot_tick[event.player_index] = -gui.boot_cache_ticks + 150
	end
	for app_name,_ in pairs(app_names) do
		local app_scripts = gui[app_name]
		if app_scripts then
			app_scripts.init_player_storage(event.player_index)
		end
	end
end

local function on_pre_player_left_game(event)
	local player = game.get_player(event.player_index)
	if not player then return end
	local player_storage = storage.snos[event.player_index]
	if player_storage then
		player_storage.app_to_load = "intentional_bug"
	end
end

local function on_gui_click(event)
	if not event.element then return end
	local player = game.get_player(event.player_index)
	if not player then return end
	local snos_phone = player.gui.screen.snos_phone
	if not (snos_phone and snos_phone.app_content) then return end

	local player_storage = storage.snos[event.player_index]
	
	local nav_bar = snos_phone.nav_bar
	if nav_bar and event.element == nav_bar.home_button then
		if snos_phone.app_content.app_load_screen then
			-- Hey you, don't do that! (this is an intentional easter egg)
			player_storage.app_to_load = (player_storage.app_to_load == "cheatz") and "MISSINGNO" or "intentional_bug"
			return
		end
		gui.open_home(player)
		snos_util.play_phone_sound(player, "utility/gui_click")
		return
	end

	-- Loaded app
	if player_storage.loaded_app then
		local app_scripts = gui[player_storage.loaded_app]
		app_scripts.on_gui_click(event)
		return
	end
	
	-- Home app
	local home_app = snos_phone.app_content.home_app
	if home_app then
		for app_name,_ in pairs(app_names) do
			local button_name = app_name.."_button"
			if event.element.name == button_name then
				player_storage.app_to_load = app_name
			end
		end
	end

	
end

local function on_init()
	storage.cookies = {}
	storage.last_boot_tick = {}
	storage.snos = {}
	for app_name,_ in pairs(app_names) do
		storage[app_name] = {}
	end
end

local function on_configuration_changed(configuration_data)
	for app_name,_ in pairs(app_names) do
		if not storage[app_name] then
			storage[app_name] = {}
			local app_scripts = gui[app_name]
			if app_scripts then
				for player_index,_ in pairs(game.players) do
					app_scripts.init_player_storage(player_index)
				end
			end
		end
	end
end

local function on_tick(event)
	for _,force in pairs(game.forces) do
		for app_name,_ in pairs(app_names) do
			local app_scripts = gui[app_name]
			if app_scripts and app_scripts.tick_force ~= nil then
				app_scripts.tick_force(force, event.tick)
			end
		end
	end

	for _,player in pairs(game.players) do
		local snos_phone = player.gui.screen.snos_phone
		if snos_phone then
			if not storage.snos[player.index] then
				-- Player left their phone running when they saved
				-- Crash it instead of bothering to fix all of the edge cases =D
				storage.snos[player.index] = {app_to_load="intentional_bug"}
			end
			if storage.snos[player.index].app_to_load then
				if snos_phone.app_content.app_load_screen then
					gui.tick_app_load_sequence(player)
				else
					gui.start_app_load_sequence(player)
				end
				goto continue
			end
			if snos_phone.boot_screen then
				gui.tick_boot_sequence(player, event.tick)
				goto continue
			end
			if snos_phone.app_content then
				for app_name,_ in pairs(app_names) do
					if snos_phone.app_content[app_name.."_app"] then
						local app_scripts = gui[app_name]
						app_scripts.tick_app(player, event.tick)
					end
				end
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
script.on_configuration_changed(on_configuration_changed)
script.on_event(defines.events.on_tick, on_tick)
script.on_event(defines.events.on_player_joined_game, on_player_joined_game)
script.on_event(defines.events.on_pre_player_left_game, on_pre_player_left_game)
script.on_event(defines.events.on_gui_click, on_gui_click)
script.on_event("open-snos", on_open_snos_input)
script.on_event(defines.events.on_lua_shortcut, on_lua_shortcut)
