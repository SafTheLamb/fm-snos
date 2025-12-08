data.raw["gui-style"].default.snos_elfazon_icon = {
	type = "image_style",
	horizontal_align = "left",
	vertical_align = "center",
	graphical_set = {
		type = "none",
		stretch_monolith_image_to_size = false,
	}
}

data:extend({
	{
		type = "sprite",
		name = "snos_elfazon_bundle",
		filename = "__snos__/graphics/elfazon/bundle.png",
		flags = {"gui"},
		size = 32
	},
	{
		type = "sprite",
		name = "snos_elfazon_flash_sale",
		filename = "__snos__/graphics/elfazon/flash_sale.png",
		flags = {"gui"},
		size = 32
	},
})

local snos_elfazon_background = util.table.deepcopy(data.raw["gui-style"].default.snos_home_background)
snos_elfazon_background.height = snos_elfazon_background.height - 32 -- make space for the timer and cookie display
data.raw["gui-style"].default.snos_elfazon_background = snos_elfazon_background
