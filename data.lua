local boot_sequence = require("boot-sequence")

-------------------------------------------------------------------------- snOS

data.raw["gui-style"].default.snos_phone = {
	type = "frame_style",
	parent = "frame",
	draw_type = "outer",
	width = 160,
	height = 304,
	top_padding = 0,
	right_padding = 0,
	bottom_padding = 0,
	left_padding = 0,
	graphical_set = {
		type = "composition",
		draw_type = "outer",
		filename = "__snos__/graphics/phone-ui.png",
		scale = 1,
		position = {0,0},
		corner_size = 20,
		top_width = 8,
		bottom_width = 8,
		left_height = 8,
		right_height = 8,
		center_width = 8,
		center_height = 8
	},
	title_style = {
		type = "label_style",
		parent = "label",
		font = "snos-title",
		font_color = {192, 255, 230},
	},
	header_filler_style = {
		type = "empty_widget_style",
		parent = "draggable_space_header",
		horizontally_stretchable = "on",
		vertically_stretchable = "on",
		height = 16,
	},
	horizontal_flow_style = {
		type = "horizontal_flow_style",
		horizontal_spacing = 0,
		padding = 0,
		margin = 0
	},
	vertical_flow_style = {
		type = "vertical_flow_style",
		vertical_spacing = 0,
		padding = 0,
		margin = 0
	},
}
data.raw["gui-style"].default.snos_background = {
	type = "frame_style",
	parent = "frame",
	top_padding = 0,
	right_padding = 0,
	bottom_padding = 0,
	left_padding = 0,
	horizontal_flow_style = {
		type = "horizontal_flow_style",
		horizontal_spacing = 0,
		padding = 0,
		margin = 0
	},
	vertical_flow_style = {
		type = "vertical_flow_style",
		vertical_spacing = 0,
		padding = 0,
		margin = 0
	},
	width = 160,
	height = 240,
	graphical_set = {
		filename = "__snos__/graphics/white.png",
		tint = {0.25, 0.25, 0.25},
		size = 64,
		horizontally_stretchable = "stretch_and_expand",
		vertically_stretchable = "stretch_and_expand"
	}
}
data.raw["gui-style"].default.snos_black = {
	type = "frame_style",
	parent = "snos_background",
	graphical_set = {
		filename = "__snos__/graphics/black.png",
		size = 64,
		horizontally_stretchable = "stretch_and_expand",
		vertically_stretchable = "stretch_and_expand"
	}
}
data.raw["gui-style"].default.snos_status_text = {
	type = "label_style",
	font = "snos-status"
}
data.raw["gui-style"].default.app_button = {
	type = "button_style",
	draw_type = "inner",
}
data.raw["gui-style"].default.snos_logo = {
	type = "image_style",
	horizontal_align = "center",
	vertical_align = "center"
}
data.raw["gui-style"].default.snos_progress_bar = {
	type = "progressbar_style",
	bar = {
		filename = "__snos__/graphics/white.png",
		size = 64
	},
	bar_width = 16,
	natural_height = 16,
	side_text_padding = 8,
	bar_background = {
		filename = "__snos__/graphics/bar-border.png",
		tint={0.1, 0.1, 0.1},
		position = {0,0},
		corner_size = 1,
		scale = 1
	}
}

for suffix,tint in pairs(boot_sequence.background_colors) do
	local copy_name = "snos_background_"..suffix
	local copy = util.table.deepcopy(data.raw["gui-style"].default["snos_background"])
	copy.graphical_set.tint = tint
	copy.height = 288
	copy.horizontal_align = "center"
	copy.vertical_align = "center"
	data.raw["gui-style"].default[copy_name] = copy
end

-------------------------------------------------------------------------- Fonts

data:extend({
	{
		type = "font",
		name = "snos-title",
		from = "default-mono",
		size = 12
	},
	{
		type = "font",
		name = "snos-status",
		from = "default-mono",
		size = 10
	}
})

-------------------------------------------------------------------------- Sprites

data:extend({
	{
		type = "sprite",
		name = "snos_logo",
		filename = "__snos__/graphics/logo-white.png",
		size = 80
	},
	{
		type = "sprite",
		name = "snos_signal_0",
		filename = "__snos__/graphics/signal_0.png",
		size = 16
	},
	{
		type = "sprite",
		name = "snos_signal_1",
		filename = "__snos__/graphics/signal_1.png",
		size = 16
	},
	{
		type = "sprite",
		name = "snos_signal_2",
		filename = "__snos__/graphics/signal_2.png",
		size = 16
	},
	{
		type = "sprite",
		name = "snos_signal_3",
		filename = "__snos__/graphics/signal_3.png",
		size = 16
	},
	{
		type = "sprite",
		name = "snos_signal_4",
		filename = "__snos__/graphics/signal_4.png",
		size = 16
	}
})

for suffix,tint in pairs(boot_sequence.foreground_colors) do
	data:extend({
		{
			type = "sprite",
			name = "snos_logo_"..suffix,
			filename = "__snos__/graphics/logo-white.png",
			size = 80,
			tint = tint
		}
	})
end

-------------------------------------------------------------------------- Sounds

data:extend({
	{
		type = "sound",
		name = "snos_bootup",
		priority = 1,
		filename = "__snos__/sounds/bootup.ogg",
		category = "gui-effect"
	},
	{
		type = "sound",
		name = "snos_logo",
		priority = 1,
		filename = "__snos__/sounds/logo.ogg",
		category = "gui-effect"
	}
})

-------------------------------------------------------------------------- Input

data:extend({
	{
		type = "custom-input",
		name = "open-snos",
		key_sequence = "ALT + P",
		consuming = "game-only",
		action = "lua"
	},
	{
		type = "shortcut",
		name = "open-snos",
		localised_name = {"shortcut-name.open-snos"},
		icon = "__snos__/graphics/phone_x56.png",
		icon_size = 56,
		order = "f[snos]",
		associated_control_input = "open-snos",
		action = "lua",
		toggleable = true,
		style = "red",
		small_icon = "__snos__/graphics/phone_x24.png",
		small_icon_size = 24,
	}
})
