local snos_util = require("scripts.snos-util")

local yulog = {
	min_ticks = 8,
	max_ticks = 20,
}

function yulog.init_player_storage(player_index)
	if not storage.yulog[player_index] then
		-- start_frame() re-initializes the per-player information each time the app is opened
		storage.yulog[player_index] = {
			--frame_ticks = 0,
			--last_frame = 0,
		}
	end
end

function yulog.start_frame(player_index, yulog_app)
	local player_storage = storage.yulog[player_index]

	player_storage.frame_ticks = storage.yulog.generator(yulog.min_ticks, yulog.max_ticks)
	local frame = nil
	if player_storage.last_frame then
		frame = storage.yulog.generator(1, 5)
		if frame <= player_storage.last_frame then
			frame = frame + 1
		end
	else
		frame = storage.yulog.generator(1, 6)
	end

	yulog_app.animation.sprite = "yule_log_frame"..frame
	player_storage.last_frame = frame
end

function yulog.open_app(player)
	if not storage.yulog.generator then
		storage.yulog.generator = game.create_random_generator()
	end
	local app_content = player.gui.screen.snos_phone.app_content
	app_content.clear()
	
	local yulog_app = app_content.add{type="frame", name="yulog_app", direction="vertical", style="snos_yulog_background"}
	yulog_app.style.width = 160
	yulog_app.style.height = 240
	yulog_app.style.vertical_align = "center"
	local animation = yulog_app.add{type="sprite", name="animation", style="snos_yulog_animation"}
	yulog.start_frame(player.index, yulog_app)
end

function yulog.tick_app(player, tick)
	local player_storage = storage.yulog[player.index]
	local frame_ticks = player_storage.frame_ticks - 1
	player_storage.frame_ticks = frame_ticks
	if frame_ticks <= 0 then
		local app_content = player.gui.screen.snos_phone.app_content
		yulog.start_frame(player.index, app_content.yulog_app)
	end
end

function yulog.on_gui_click(event)
	
end

return yulog
