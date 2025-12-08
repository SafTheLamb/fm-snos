local snos_util = require("scripts.snos-util")

local cc3k = {
	candy_per_second = {
		machine = 0.1,
		machine_mk2 = 1,
		machine_mk3 = 16,
		grandma = 1024
	},
	base_cost = {
		machine = 10,
		machine_mk2 = 200,
		machine_mk3 = 8000,
		grandma = 640000
	},
	cookie_prereq = {
		machine = 0,
		machine_mk2 = 5,
		machine_mk3 = 20,
		grandma = 100
	},
	cookie_bonus_ratio = 10
}

function cc3k.init_player_storage(player_index)
	if not storage.cc3k[player_index] then
		storage.cc3k[player_index] = {
			candy = 0,
			machine = 0,
			machine_mk2 = 0,
			machine_mk3 = 0,
			grandma = 0,
			app_cookies = 0,
			candy_progress = 0,
			last_tick = 0
		}
	end
end

function cc3k.get_cookie_cost(player_index)
	local player_storage = storage.cc3k[player_index]
	local count = player_storage.app_cookies
	local base = 1 + (count/5)
	local exp = 1.1 + (count/50)
	return math.floor(10 * math.pow(base, exp))
end

function cc3k.get_machine_cost(player_index, tier_name)
	local player_storage = storage.cc3k[player_index]
	local count = player_storage[tier_name]
	local base = 1 + (count/10)
	local exp = 1 + (count/100)
	return math.floor(cc3k.base_cost[tier_name] * math.pow(base, exp))
end

function cc3k.get_machine_cps(player_index, tier_name)
	local player_storage = storage.cc3k[player_index]
	local count = player_storage[tier_name]
	local cookies = player_storage.app_cookies
	return cc3k.candy_per_second[tier_name] * count * (1 + cookies/cc3k.cookie_bonus_ratio)
end

function cc3k.get_machine_display_caption(player_index, tier_name)
	local player_storage = storage.cc3k[player_index]
	local count = player_storage[tier_name]
	return {"snos-label.machine-display", count, {"snos-label."..tier_name}}
end

function cc3k.get_machine_cps_caption(player_index, tier_name)
	return {"snos-label.machine-cps", cc3k.get_machine_cps(player_index, tier_name)}
end

function cc3k.get_machine_cost_caption(player_index, tier_name)
	return {"snos-label.cost", {"snos-label.candy-count", cc3k.get_machine_cost(player_index, tier_name)}}
end

function cc3k.add_machine_gui(cc3k_app, tier_name)
	local tier_panel = cc3k_app.add{type="flow", name=tier_name.."_panel", direction="vertical"}
	tier_panel.style.width = 160
	local line = tier_panel.add{type="line", name="line", direction="horizontal", style="snos_line"}
	line.style.width = 160
	local display = tier_panel.add{type="flow", name="display", direction="horizontal"}
	local icon = display.add{type="sprite", name="icon", sprite="snos_cc3k_"..tier_name, style="snos_cc3k_icon"}
	local count = display.add{type="label", name="count", style="snos_status_label"}
	count.style.vertical_align = "center"
	local cps = tier_panel.add{type="label", name="cps", style="snos_status_label"}
	local cost = tier_panel.add{type="label", name="cost", style="snos_status_label"}
	local button = tier_panel.add{type="button", name="button", caption={"snos-label.buy-item", {"snos-label."..tier_name.."_short"}}, style="snos_app_button"}
	button.style.horizontal_align = "center"
end

function cc3k.update_machine_gui(player_index, cc3k_app, tier_name)
	local tier_panel = cc3k_app[tier_name.."_panel"]
	local player_storage = storage.cc3k[player_index]
	tier_panel.display.count.caption = cc3k.get_machine_display_caption(player_index, tier_name)
	tier_panel.cps.caption = cc3k.get_machine_cps_caption(player_index, tier_name)
	tier_panel.cost.caption = cc3k.get_machine_cost_caption(player_index, tier_name)
	tier_panel.visible = player_storage.app_cookies >= cc3k.cookie_prereq[tier_name]
end

function cc3k.get_cookie_display_caption(player_index)
	local player_storage = storage.cc3k[player_index]
	local cookies = player_storage.app_cookies
	return {"snos-label.cookie-display", cookies}
end

function cc3k.get_cookie_cps_bonus_caption(player_index)
	local player_storage = storage.cc3k[player_index]
	local cookies = player_storage.app_cookies
	return {"snos-label.cps-bonus", math.floor(100 * cookies/cc3k.cookie_bonus_ratio)}
end

function cc3k.get_cookie_cost_caption(player_index)
	return {"snos-label.cost", {"snos-label.candy-count", cc3k.get_cookie_cost(player_index)}}
end

function cc3k.update_candy_gui(player_index, cc3k_app)
	local candy_panel = cc3k_app.candy_panel
	local player_storage = storage.cc3k[player_index]
	candy_panel.display.count.caption = {"snos-label.candy-count", player_storage.candy}
end

function cc3k.update_gui(player_index, cc3k_app)
	cc3k.update_candy_gui(player_index, cc3k_app)
	cc3k.update_machine_gui(player_index, cc3k_app, "machine")
	cc3k.update_machine_gui(player_index, cc3k_app, "machine_mk2")
	cc3k.update_machine_gui(player_index, cc3k_app, "machine_mk3")
	cc3k.update_machine_gui(player_index, cc3k_app, "grandma")

	local cookie_panel = cc3k_app.cookie_panel
	cookie_panel.display.count.caption = cc3k.get_cookie_display_caption(player_index)
	cookie_panel.bonus.caption = cc3k.get_cookie_cps_bonus_caption(player_index)
	-- cookie_panel.bonus.visible = storage.cc3k[player_index].app_cookies > 0
	cookie_panel.cost.caption = cc3k.get_cookie_cost_caption(player_index)
end

function cc3k.open_app(player)
	local app_content = player.gui.screen.snos_phone.app_content
	app_content.clear()
	local player_storage = storage.cc3k[player.index]

	local cc3k_app = app_content.add{type="scroll-pane", name="cc3k_app", direction="vertical", style="snos_home_background", horizontal_scroll_policy="never"}

	-- Candy
	local candy_panel = cc3k_app.add{type="flow", name="candy_panel", direction="vertical"}
	candy_panel.style.width = 160
	local candy_display = candy_panel.add{type="flow", name="display", direction="horizontal"}
	candy_display.style.height = 24
	candy_display.style.horizontal_spacing = 4
	local candy_icon = candy_display.add{type="sprite", name="icon", sprite="snos_cc3k_candy", style="snos_cc3k_icon"}
	local candy_count = candy_display.add{type="label", name="count", style="snos_status_label"}
	candy_count.style.vertical_align = "center"
	local candy_button = candy_panel.add{type="button", name="button", caption={"snos-label.make-candy"}, style="snos_app_button"}

	cc3k.add_machine_gui(cc3k_app, "machine")
	cc3k.add_machine_gui(cc3k_app, "machine_mk2")
	cc3k.add_machine_gui(cc3k_app, "machine_mk3")
	cc3k.add_machine_gui(cc3k_app, "grandma")
	
	local cookie_panel = cc3k_app.add{type="flow", name="cookie_panel", direction="vertical"}
	cookie_panel.style.width = 160
	local cookie_line = cookie_panel.add{type="line", name="cookie_line", direction="horizontal", style="snos_line"}
	cookie_line.style.width = 160
	local cookie_display = cookie_panel.add{type="flow", name="display", direction="horizontal"}
	local cookie_icon = cookie_display.add{type="sprite", name="icon", sprite="snos_cookie", style="snos_cc3k_icon"}
	local cookie_count = cookie_display.add{type="label", name="count", style="snos_status_label"}
	cookie_count.style.vertical_align = "center"
	local cookie_bonus = cookie_panel.add{type="label", name="bonus", style="snos_status_label"}
	cookie_bonus.style.height = 12
	local cookie_cost = cookie_panel.add{type="label", name="cost", style="snos_status_label"}
	cookie_cost.style.height = 12
	local cookie_button = cookie_panel.add{type="button", name="button", caption={"snos-label.buy-item", {"snos-label.cookie"}}, style="snos_app_button"}

	cc3k.update_gui(player.index, cc3k_app)
end

function cc3k.tick_app(player, tick)
	local player_storage = storage.cc3k[player.index]
	local dt = (tick-player_storage.last_tick) / 60

	local cps = 0
	cps = cps + cc3k.get_machine_cps(player.index, "machine")
	cps = cps + cc3k.get_machine_cps(player.index, "machine_mk2")
	cps = cps + cc3k.get_machine_cps(player.index, "machine_mk3")
	cps = cps + cc3k.get_machine_cps(player.index, "grandma")
	local tick_candies = cps * dt
	player_storage.candy = player_storage.candy + math.floor(tick_candies)
	player_storage.candy_progress = player_storage.candy_progress + tick_candies % 1
	if player_storage.candy_progress >= 1 then
		player_storage.candy_progress = player_storage.candy_progress - 1
		player_storage.candy = player_storage.candy + 1
	end
	cc3k.update_candy_gui(player.index, player.gui.screen.snos_phone.app_content.cc3k_app)

	player_storage.last_tick = tick
end

function cc3k.check_tier_click(player_index, cc3k_app, tier_name, element)
	local machine_panel = cc3k_app[tier_name.."_panel"]
	if element == machine_panel.button then
		local player_storage = storage.cc3k[player_index]
		local cost = cc3k.get_machine_cost(player_index, tier_name)
		if player_storage.candy >= cost then
			player_storage.candy = player_storage.candy - cost
			player_storage[tier_name] = player_storage[tier_name] + 1
			cc3k.update_candy_gui(player_index, cc3k_app)
			cc3k.update_machine_gui(player_index, cc3k_app, tier_name)
		end
	end
end

function cc3k.on_gui_click(event)
	local player = game.get_player(event.player_index)
	if not player then return end
	local snos_phone = player.gui.screen.snos_phone
	if not (snos_phone and snos_phone.app_content) then return end
	local player_storage = storage.cc3k[player.index]

	local cc3k_app = snos_phone.app_content.cc3k_app
	if cc3k_app then
		if event.element == cc3k_app.candy_panel.button then
			player_storage.candy = player_storage.candy + 1
			cc3k_app.candy_panel.display.count.caption = {"snos-label.candy-count", player_storage.candy}
			snos_util.play_phone_sound(player, "utility/gui_click")
			return
		end
		cc3k.check_tier_click(player.index, cc3k_app, "machine", event.element)
		cc3k.check_tier_click(player.index, cc3k_app, "machine_mk2", event.element)
		cc3k.check_tier_click(player.index, cc3k_app, "machine_mk3", event.element)
		cc3k.check_tier_click(player.index, cc3k_app, "grandma", event.element)
		if event.element == cc3k_app.cookie_panel.button then
			local cost = cc3k.get_cookie_cost(player.index)
			if player_storage.candy >= cost then
				player_storage.candy = player_storage.candy - cost
				player_storage.app_cookies = player_storage.app_cookies + 1
				cc3k.update_gui(player.index, cc3k_app)
				snos_util.add_cookies(player, 1)				
			end
		end
	end
end

return cc3k
