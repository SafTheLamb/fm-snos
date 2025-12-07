data.raw["gui-style"].default.snos_cc3k_icon = {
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
		name = "snos_cc3k_candy",
		filename = "__snos__/graphics/cc3k/candy.png",
		flags = {"gui"},
		size = 24
	},
	{
		type = "sprite",
		name = "snos_cc3k_machine",
		filename = "__snos__/graphics/cc3k/machine.png",
		flags = {"gui"},
		size = 24
	},
	{
		type = "sprite",
		name = "snos_cc3k_machine_mk2",
		filename = "__snos__/graphics/cc3k/machine_mk2.png",
		flags = {"gui"},
		size = 24
	},
	{
		type = "sprite",
		name = "snos_cc3k_machine_mk3",
		filename = "__snos__/graphics/cc3k/machine_mk3.png",
		flags = {"gui"},
		size = 24
	},
	{
		type = "sprite",
		name = "snos_cc3k_grandma",
		filename = "__snos__/graphics/cc3k/grandma.png",
		flags = {"gui"},
		size = 24
	}
})
