local snos_util = require("scripts.snos-util")

local cc3k = {}

function cc3k.init_player_storage(player_index)
	if not storage.cc3k[player_index] then
		storage.cc3k[player_index] = {
			candy = 0,
			machine = 0,
			machine_mk2 = 0
		}
	end
end

function cc3k.open_app(player)
	local app_content = player.gui.screen.snos_phone.app_content
	app_content.clear()
	local player_storage = storage.cc3k[player.index]

	local cc3k_app = app_content.add{type="frame", name="cc3k_app", direction="vertical", style="snos_background"}
	local candy_label = cc3k_app.add{type="label", name="candy_label", caption={"label-name.candy", player_storage.candy}, style="snos_status_label"}
	local candy_button = cc3k_app.add{type="button", name="candy_button", caption={"button-name.candy"}}
end

function cc3k.tick_app(player)
	local app_content
end

function cc3k.on_gui_click(event)
	local player = game.get_player(event.player_index)
	if not player then return end
	local snos_phone = player.gui.screen.snos_phone
	if not (snos_phone and snos_phone.app_content) then return end
	local player_storage = storage.cc3k[event.player_index]

	local cc3k_app = snos_phone.app_content.cc3k_app
	if cc3k_app then
		if event.element == cc3k_app.candy_button then
			player_storage.candy = player_storage.candy + 1
			cc3k_app.candy_label.caption = {"label-name.candy", player_storage.candy}
			snos_util.play_phone_sound(player, "utility/gui_click")
			return
		end
	end
end

return cc3k
