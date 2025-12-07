local snos_util = require("scripts.snos-util")

local elfazon = {
	deal_frequency = 9030,
	starting_delay = 450,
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
			["lamp"] = 5,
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
			["science-lab"] = 1,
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
			["electric-circuit"] = 5,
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
			["express-underground-transport-belt"] = 10,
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
			["exoskeleton"] = 1,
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
			["wood-chest"] = 5,
			["coal"] = 100,
			["raw-fish"] = 10,
			["burner-mining-drill"] = 2,
			["wall"] = 10,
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
	end
end


-------------------------------------------------------------------------- GUI

function elfazon.update_gui(player_index, elfazon_app)
end

function elfazon.open_app(player)
	
end

function elfazon.add_deal_gui(player_index, deal_index, elfazon_app)

end

-------------------------------------------------------------------------- Setup

function elfazon.get_item_amount(force_index, category_name, item_name, scale)
	local force_storage = storage.elfazon_force[force_index]
	local base_count = elfazon.deal_items[category_name][item_name]
	local scaled_count = (scale or 1) * base_count
	local random_count = force_storage.generator(scaled_count, scaled_count * 2)
	return random_count,(elfazon.base_costs[category_name] * random_count / base_count)
end

function elfazon.add_item_deal(force_index)
	local force_storage = storage.elfazon_force[force_index]
	local category_index = force_storage.generator(1, elfazon.category_count)
	local category_name = elfazon.category_names[category_index]
	local item_index = force_storage.generator(1, elfazon.item_count[category_name])
	local item_name = elfazon.item_names[category_name][item_index]
	local item_count,item_price = elfazon.get_item_count(force_index, category_name, item_name)
	local deal = {
		price = math.max(1, math.floor(item_price + 0.5)),
		items = {
			[item_name] = item_count
		}
	}
	table.insert(force_storage.deals, deal)
end

function elfazon.add_bundle_deal(force_index)
	local force_storage = storage.elfazon_force[force_index]
	local category_index = force_storage.generator(1, elfazon.category_count)
	local category_name = elfazon.category_names[category_index]
	local deal = {
		price = 0,
		deal_name = {"snos-label."..category_name.."_bundle"..force_storage.generator(1, 3)},
		items = {}
	}
	local category_item_count = elfazon.item_count[category_name]
	local bundle_item_count = force_storage.generator(2,math.min(category_item_count - 1, 5))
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
	deal.price = math.max(1, math.floor(price_scale * item_price + 0.5))
	table.insert(force_storage.deals, deal)

end

function elfazon.add_flash_sale_deal(force_index)
	local force_storage = storage.elfazon_force[force_index]
	local category_index = force_storage.generator(1, elfazon.category_count)
	local category_name = elfazon.category_names[category_index]
	local item_index = force_storage.generator(1, elfazon.item_count[category_name])
	local item_name = elfazon.item_names[category_name][item_index]
	local item_count,item_price = elfazon.get_item_count(force_index, category_name, item_name, force_storage.generator(2, 5))
	local price_scale = 0.4 + 0.3 * force_storage.generator()
	local deal = {
		price = math.max(1, math.floor(price_scale * item_price + 0.5)),
		deal_name = {"snos-label.flash-sale"},
		items = {
			[item_name] = item_count
		}
	}
	table.insert(force_storage.deals, deal)
end

function elfazon.refresh_deals(force)
	local force_storage = storage.elfazon_force[force.index]
	force_storage.deals = {}
	elfazon.add_flash_sale_deal(force.index)
	elfazon.add_item_deal(force.index)
	elfazon.add_item_deal(force.index)
	elfazon.add_item_deal(force.index)
	elfazon.add_bundle_deal(force.index)
	for _,player in pairs(force.players) do
		local player_storage = storage.elfazon_force[player.index]
		player_storage.bought_deals = {}
	end
	for _,player in pairs(force.connected_players) do
		local snos_phone = player.gui.screen.snos_phone
		if snos_phone and snos_phone.app_content then
			local elfazon_app = snos_phone.app_content.elfazon_app
			if elfazon_app then
				elfazon.update_gui(player.index, elfazon_app)
			end
		end
	end
end

function elfazon.init_player_storage(player_index)
	if not storage.elfazon_player[player_index] then
		storage.elfazon_player[player_index] = {
			bought_deals = {}
		}
	end
end

function elfazon.try_init_force(force_index)
	if not storage.elfazon_force[force_index] then
		storage.elfazon_force[force_index] = {
			last_deal_tick = -elfazon.deal_frequency + starting_delay,
			generator = game.create_random_generator(math.random(342, 4294967295)),
			deals = {}
		}
	end
end

-------------------------------------------------------------------------- Updating

function elfazon.on_gui_click(event)
end

function elfazon.tick_app(player, tick)
end

function elfazon.tick_force(force, tick)
	elfazon.try_init_force(force.index)
	local force_storage = storage.elfazon_force[force.index]
	if tick - force_storage.last_deal_tick > elfazon.deal_frequency then
		elfazon.refresh_deals(force)
	end
end

return elfazon
