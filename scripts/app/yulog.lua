local snos_util = require("scripts.snos-util")

local yulog = {
	frame_ticks = {},
	last_frame = {},
	min_ticks = 8,
	max_ticks = 20,
}

function yulog.init_player_storage(player_index)
end

function yulog.start_frame(player_index, yulog_app)
	yulog.frame_ticks[player_index] = yulog.generator(yulog.min_ticks, yulog.max_ticks)
	local frame = nil
	if yulog.last_frame[player_index] then
		frame = yulog.generator(1, 5)
		if frame <= yulog.last_frame[player_index] then
			frame = frame + 1
		end
	else
		frame = yulog.generator(1, 6)
	end

	yulog_app.animation.sprite = "yule_log_frame"..frame
	yulog.last_frame[player_index] = frame
end

function yulog.open_app(player)
	if not yulog.generator then
		yulog.generator = game.create_random_generator()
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
	local frame_ticks = yulog.frame_ticks[player.index]
	frame_ticks = frame_ticks - 1
	yulog.frame_ticks[player.index] = frame_ticks
	if frame_ticks <= 0 then
		local app_content = player.gui.screen.snos_phone.app_content
		yulog.start_frame(player.index, app_content.yulog_app)
	end
end

function yulog.on_gui_click(event)
	
end

return yulog
