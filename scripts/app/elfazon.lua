local snos_util = require("scripts.snos-util")

local elfazon = {
	deal_frequency = 9030,
	starting_delay = 60,--450,
	deal_items = {
		transport = {
			["transport-belt"] = 30,
			["fast-transport-belt"] = 20,
			["underground-belt"] = 10,
			["fast-underground-belt"] = 6,
			["splitter"] = 3,
			["fast-splitter"] = 2,
			["pipe"] = 20,
			["pipe-to-ground"] = 4,
			["pump"] = 1,
			["heat-pipe"] = 4
		},
		logistics = {
			["steel-chest"] = 3,
			["inserter"] = 5,
			["long-handed-inserter"] = 3,
			["fast-inserter"] = 3,
			["storage-tank"] = 1,
			["pump"] = 1,
			["storage-chest"] = 1,
			["passive-provider-chest"] = 1,
		},
		electric = {
			["small-electric-pole"] = 10,
			["medium-electric-pole"] = 5,
			["big-electric-pole"] = 2,
			["solar-panel"] = 3,
			["accumulator"] = 1,
			["small-lamp"] = 5,
			["display-panel"] = 1
		},
		trains = {
			["rail"] = 100,
			["train-stop"] = 2,
			["locomotive"] = 1,
			["cargo-wagon"] = 1,
			["fluid-wagon"] = 1
		},
		assembly = {
			["stone-furnace"] = 5,
			["steel-furnace"] = 3,
			["assembling-machine-1"] = 5,
			["assembling-machine-2"] = 3,
			["electric-mining-drill"] = 3,
			["oil-refinery"] = 1,
			["chemical-plant"] = 2,
			["lab"] = 1,
		},
		ground = {
			["landfill"] = 20,
			["stone-brick"] = 50,
			["concrete"] = 15,
			["hazard-concrete"] = 40,
			["cliff-explosives"] = 2,
		},
		raw = {
			["wood"] = 50,
			["iron-ore"] = 200,
			["copper-ore"] = 200,
			["stone"] = 200,
			["crude-oil-barrel"] = 5
		},
		material = {
			["iron-plate"] = 50,
			["copper-plate"] = 50,
			["solid-fuel"] = 20,
			["steel-plate"] = 10,
			["plastic-bar"] = 20,
			["petroleum-gas-barrel"] = 5,
			["light-oil-barrel"] = 5,
			["heavy-oil-barrel"] = 5
		},
		intermediates = {
			["iron-gear-wheel"] = 10,
			["iron-stick"] = 10,
			["copper-cable"] = 20,
			["electronic-circuit"] = 5,
			["advanced-circuit"] = 2,
			["sulfur"] = 10,
			["battery"] = 5,
		},
		science = {
			["automation-science-pack"] = 50,
			["logistic-science-pack"] = 40,
			["chemical-science-pack"] = 30,
			["production-science-pack"] = 10,
			["utility-science-pack"] = 10
		},
		complex = {
			["lubricant-barrel"] = 5,
			["sulfuric-acid-barrel"] = 5,
			["engine-unit"] = 2,
			["electric-engine-unit"] = 1,
			["uranium-ore"] = 50,
			["uranium-235"] = 1,
			["processing-unit"] = 5,
			["low-density-structure"] = 5,
			["rocket-fuel"] = 5,
		},
		deluxe = {
			["express-transport-belt"] = 40,
			["express-underground-belt"] = 10,
			["express-splitter"] = 4,
			["substation"] = 1,
			["electric-furnace"] = 2,
			["assembling-machine-3"] = 2,
			["bulk-inserter"] = 5,
			["car"] = 1,
			["speed-module"] = 2,
			["speed-module-2"] = 1,
			["productivity-module"] = 2,
			["productivity-module-2"] = 1,
			["efficiency-module"] = 5,
			["efficiency-module-2"] = 2,
			["construction-robot"] = 5,
			["logistic-robot"] = 5,
			["exoskeleton-equipment"] = 1,
			["roboport"] = 1
		},
		singles_night = {
			["repair-pack"] = 10,
			["modular-armor"] = 1,
			["solar-panel-equipment"] = 3,
			["battery-equipment"] = 1,
			["night-vision-equipment"] = 1,
			["personal-roboport-equipment"] = 1,
			["construction-robot"] = 3,
			["logistic-robot"] = 2,
		},
		naughty = {
			["burner-inserter"] = 10,
			["wooden-chest"] = 5,
			["coal"] = 100,
			["raw-fish"] = 10,
			["burner-mining-drill"] = 2,
			["stone-wall"] = 10,
			["firearm-magazine"] = 20,
			["flamethrower-ammo"] = 5,
			["land-mine"] = 3,
			["uranium-238"] = 5
		}
	},
	base_costs = {
		transport = 2,
		logistics = 3,
		electric = 3,
		trains = 3,
		ground = 1,
		assembly = 3,
		raw = 1,
		material = 2,
		intermediates = 3,
		science = 5,
		complex = 5,
		deluxe = 20,
		singles_night = 5,
		naughty = 0.5
	}
}

elfazon.category_count = 0
elfazon.category_names = {}
elfazon.item_count = {}
elfazon.item_names = {}
for category_name,entries in pairs(elfazon.deal_items) do
	elfazon.category_count = elfazon.category_count + 1
	elfazon.category_names[elfazon.category_count] = category_name
	elfazon.item_count[category_name] = 0
	elfazon.item_names[category_name] = {}
	for item_name,_ in pairs(entries) do
		elfazon.item_count[category_name] = elfazon.item_count[category_name] + 1
		elfazon.item_names[category_name][elfazon.item_count[category_name]] = item_name
		-- Error checking
		if not (prototypes.item[item_name] or prototypes.entity[item_name]) then
			assert(false, "Prototype "..item_name.." does not exist")
		end
	end
end

-------------------------------------------------------------------------- GUI

local function get_item_localised_name(name)
	if prototypes.item[name] then
		return prototypes.item[name].localised_name
	elseif prototypes.entity[name] then
		return prototypes.entity[name].localised_name
	end
end

local function get_item_sprite(name)
	if helpers.is_valid_sprite_path("item/"..name) then
		return "item/"..name
	elseif helpers.is_valid_sprite_path("entity/"..name) then
		return "entity/"..name
	end
end

function elfazon.get_timer_caption(player, tick)
	local force_storage = storage.elfazon.force[player.force.index]
	local refresh_ticks = elfazon.deal_frequency - (tick - force_storage.last_deal_tick)
	local refresh_seconds = math.floor(refresh_ticks / 60) % 60
	local refresh_minutes = math.floor(refresh_ticks / 3600) % 60
	local mtext = (refresh_minutes < 10) and "0"..tostring(refresh_minutes) or tostring(refresh_minutes)
	local stext = (refresh_seconds < 10) and "0"..tostring(refresh_seconds) or tostring(refresh_seconds)
	return {"snos-label.refresh-time", {"snos-label.phone-time", mtext, stext}}
end

function elfazon.get_cookie_caption(player)
	return {"snos-label.cookie-display", snos_util.get_cookies(player)}
end

function elfazon.update_gui(player, elfazon_app)
	local player_storage = storage.elfazon[player.index]
	local force = player.force
	local force_storage = storage.elfazon.force[force.index]

	elfazon_app.cookies.count.caption = elfazon.get_cookie_caption(player)
	local deals = elfazon_app.deals
	deals.clear()
	
	if not force_storage.deals then
		local line = deals.add{type="line", name="line", direction="horizontal", style="snos_line"}
		line.style.width = 160
		deals.add{type="label", name="nothing_yet", caption={"snos-label.nothing-yet"}, style="snos_status_label"}
		deals.add{type="label", name="come_back_later", caption={"snos-label.come-back-later"}, style="snos_status_label"}
		return
	end
	for i,deal in pairs(force_storage.deals) do
		local deal_content = deals.add{type="flow", name="deal_"..i, direction="vertical"}
		deal_content.style.vertical_align = "center"
		deal_content.style.width = 160
		if i > 1 then
			local line = deal_content.add{type="line", name="line", direction="horizontal", style="snos_line"}
			line.style.width = 160
		end
		local display = deal_content.add{type="flow", name="display", direction="horizontal"}
		display.style.horizontal_align = "left"
		display.style.width = 160
		local icon = display.add{type="sprite", name="icon", sprite=deal.icon, style="snos_elfazon_icon"}
		icon.style.size = 32
		icon.style.stretch_image_to_widget_size = true
		local info = display.add{type="flow", name="info", direction="vertical"}
		info.style.horizontal_align = "left"
		if deal.name then
			local deal_name = info.add{type="label", name="deal_name", caption=deal.name, style="snos_status_label"}
			deal_name.style.height = 12
		end
		for item_name,item_count in pairs(deal.items) do
			local item = info.add{type="flow", name=item_name, direction="horizontal"}
			local item_sprite = get_item_sprite(item_name)
			if item_sprite and deal.icon ~= item_sprite then
				local item_icon = item.add{type="sprite", name="item_icon", sprite=item_sprite, style="snos_elfazon_icon"}
				item_icon.style.size = 16
				item_icon.style.stretch_image_to_widget_size = true
			end
			local item_label = item.add{type="label", name="item_label_"..item_name, caption={"snos-label.elfazon-item", item_count, get_item_localised_name(item_name)}, style="snos_status_label"}
			item_label.style.height = 16
		end
		local price = deal_content.add{type="label", name="price", caption={"snos-label.cost", {"snos-label.cookie-display", deal.price}}, style="snos_status_label"}
		price.style.height = 16
		local button = deal_content.add{type="button", name="button", caption={"snos-label.buy-deal"}, style="snos_app_button"}
		local player_cookies = snos_util.get_cookies(player)
		if player_storage.bought_deals[i] then
			button.enabled = false
			button.caption = {"snos-label.purchased"}
		elseif player_cookies < deal.price then
			button.enabled = false
		end
	end
end

function elfazon.open_app(player)
	local app_content = player.gui.screen.snos_phone.app_content
	app_content.clear()
	local player_storage = storage.elfazon[player.index]
	local force = player.force
	local force_storage = storage.elfazon.force[force.index]
	
	local elfazon_app = app_content.add{type="flow", name="elfazon_app", direction="vertical"}
	elfazon_app.style.vertical_spacing = 0
	local timer = elfazon_app.add{type="label", name="timer", caption="", style="snos_status_label"}
	timer.style.height = 16
	local deals = elfazon_app.add{type="scroll-pane", name="deals", direction="vertical", style="snos_elfazon_background", horizontal_scroll_policy="never"}
	local cookies = elfazon_app.add{type="flow", name="cookies", direction="horizontal"}
	cookies.style.horizontal_align = "right"
	cookies.style.width = 160
	local cookie_count = cookies.add{type="label", name="count", caption=elfazon.get_cookie_caption(player), style="snos_status_label"}
	local cookie_icon = cookies.add{type="sprite", name="icon", sprite="snos_cookie", style="snos_logo"}
	-- cookie_icon.style.size = 16
	elfazon.update_gui(player, elfazon_app)
end

-------------------------------------------------------------------------- Setup

function elfazon.get_item_count(force_index, category_name, item_name, scale)
	local force_storage = storage.elfazon.force[force_index]
	local base_count = elfazon.deal_items[category_name][item_name]
	local scaled_count = (scale or 1) * base_count
	local random_count = force_storage.generator(scaled_count, scaled_count * 2)
	return random_count,(elfazon.base_costs[category_name] * random_count / base_count)
end

function elfazon.add_item_deal(force_index)
	local force_storage = storage.elfazon.force[force_index]
	local category_index = force_storage.generator(1, elfazon.category_count)
	local category_name = elfazon.category_names[category_index]
	local item_index = force_storage.generator(1, elfazon.item_count[category_name])
	local item_name = elfazon.item_names[category_name][item_index]
	local item_count,item_price = elfazon.get_item_count(force_index, category_name, item_name)
	local deal = {
		price = math.max(1, math.floor(item_price + 0.5)),
		icon = get_item_sprite(item_name),
		items = {
			[item_name] = item_count
		}
	}
	table.insert(force_storage.deals, deal)
end

function elfazon.add_bundle_deal(force_index)
	local force_storage = storage.elfazon.force[force_index]
	local category_index = force_storage.generator(1, elfazon.category_count)
	local category_name = elfazon.category_names[category_index]
	local deal = {
		price = 0,
		icon = "snos_elfazon_bundle",
		name = {"snos-label."..category_name.."_bundle"..force_storage.generator(1, 3)},
		items = {}
	}
	local category_item_count = elfazon.item_count[category_name]
	local bundle_item_count = force_storage.generator(3,math.min(category_item_count - 1, 5))
	for i=1,bundle_item_count do
		local item_index = force_storage.generator(1, category_item_count)
		while deal.items[item_index] ~= nil do
			item_index = (item_index + 1)
			if item_index > category_item_count then
				item_index = 1
			end
		end
		local item_name = elfazon.item_names[category_name][item_index]
		local item_count,item_price = elfazon.get_item_count(force_index, category_name, item_name)
		deal.price = deal.price + item_price
		deal.items[item_name] = item_count
	end
	local price_scale = 0.5 + 0.4 * force_storage.generator()
	deal.price = math.max(1, math.floor(price_scale * deal.price + 0.5))
	table.insert(force_storage.deals, deal)
end

function elfazon.add_flash_sale_deal(force_index)
	local force_storage = storage.elfazon.force[force_index]
	local category_index = force_storage.generator(1, elfazon.category_count)
	local category_name = elfazon.category_names[category_index]
	local item_index = force_storage.generator(1, elfazon.item_count[category_name])
	local item_name = elfazon.item_names[category_name][item_index]
	local item_count,item_price = elfazon.get_item_count(force_index, category_name, item_name, force_storage.generator(2, 5))
	local price_scale = 0.4 + 0.3 * force_storage.generator()
	local deal = {
		price = math.max(1, math.floor(price_scale * item_price + 0.5)),
		name = {"snos-label.flash-sale"},
		icon = "snos_elfazon_flash_sale",
		items = {
			[item_name] = item_count
		}
	}
	table.insert(force_storage.deals, deal)
end

function elfazon.refresh_deals(force)
	local force_storage = storage.elfazon.force[force.index]
	force_storage.deals = {}
	elfazon.add_item_deal(force.index)
	elfazon.add_item_deal(force.index)
	elfazon.add_item_deal(force.index)
	elfazon.add_bundle_deal(force.index)
	elfazon.add_flash_sale_deal(force.index)
	for _,player in pairs(force.players) do
		local player_storage = storage.elfazon[player.index]
		if player_storage then
			player_storage.bought_deals = {}
		end
	end
	for _,player in pairs(force.connected_players) do
		local snos_phone = player.gui.screen.snos_phone
		if snos_phone and snos_phone.app_content then
			local elfazon_app = snos_phone.app_content.elfazon_app
			if elfazon_app then
				elfazon.update_gui(player, elfazon_app)
			end
		end
	end
end

function elfazon.init_player_storage(player_index)
	if not storage.elfazon[player_index] then
		storage.elfazon[player_index] = {
			bought_deals = {}
		}
	end
end

function elfazon.try_init_force(force_index)
	if not storage.elfazon.force then
		storage.elfazon.force = {}
	end
	if not storage.elfazon.force[force_index] then
		storage.elfazon.force[force_index] = {
			last_deal_tick = -elfazon.deal_frequency + elfazon.starting_delay,
			generator = game.create_random_generator(math.random(342, 4294967295)),
			deals = nil -- Kept nil on purpose, set to {} in refresh_deals()
		}
	end
end

-------------------------------------------------------------------------- Updating

function elfazon.schedule_delivery(player, deal)
	if player.surface and not player.surface.platform then
		local cargo_pod = player.surface.create_entity{name="cargo-pod", position=player.position, force=player.force}
		cargo_pod.cargo_pod_destination = {type=defines.cargo_destination.surface, surface=player.surface, position=player.position}
		cargo_pod.force_finish_ascending()
		local cargo_inventory = cargo_pod.get_inventory(defines.inventory.cargo_unit)
		for item_name,item_count in pairs(deal.items) do
			local items_inserted = cargo_inventory.insert({name=item_name, count=item_count})
		end
		return
	end
	for item_name,item_count in pairs(deal.items) do
		local items_inserted = player.insert({name=item_name, count=item_count})
		if items_inserted < item_count and player.surface then
			player.surface.spill_item_stack{position=player.position, stack={name=item_name, count=item_count-items_inserted}, force=player.force}
		end
	end
end

function elfazon.on_gui_click(event)
	local player = game.get_player(event.player_index)
	if not player then return end
	local snos_phone = player.gui.screen.snos_phone
	if not (snos_phone and snos_phone.app_content) then return end
	local player_storage = storage.elfazon[player.index]
	local force_storage = storage.elfazon.force[player.force.index]
	
	local elfazon_app = snos_phone.app_content.elfazon_app
	if elfazon_app and elfazon_app.deals then
		for i,deal in pairs(force_storage.deals or {}) do
			local deal_button = elfazon_app.deals["deal_"..i].button
			if event.element == deal_button then
				if not player_storage.bought_deals[i] and snos_util.get_cookies(player) >= deal.price then
					if player.surface and player.surface.platform then
						game.print("Elfazon does not service Space platforms. We're terribly sorry for the inconvenience.")
						goto continue
					end
					snos_util.add_cookies(player, -deal.price)
					elfazon.schedule_delivery(player, deal)
					player_storage.bought_deals[i] = true
					elfazon.update_gui(player, elfazon_app)
				end
			end
		end
		::continue::
	end
end

function elfazon.tick_app(player, tick)
	local snos_phone = player.gui.screen.snos_phone
	if not snos_phone then return end
	local elfazon_app = snos_phone.app_content.elfazon_app
	if not elfazon_app then return end
	elfazon_app.timer.caption = elfazon.get_timer_caption(player, tick)
end

function elfazon.tick_force(force, tick)
	elfazon.try_init_force(force.index)
	local force_storage = storage.elfazon.force[force.index]
	if tick - force_storage.last_deal_tick > elfazon.deal_frequency then
		elfazon.refresh_deals(force)
		force_storage.last_deal_tick = tick
	end
end

return elfazon
