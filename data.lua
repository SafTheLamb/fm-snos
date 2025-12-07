require("prototypes.app.cc3k")
require("prototypes.app.elfazon")
require("prototypes.app.yulog")

local app_names = require("app-names")
local boot_sequence = require("boot-sequence")

-------------------------------------------------------------------------- snOS Style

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
		filename = "__snos__/graphics/phone_border.png",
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
local snos_error_background = util.table.deepcopy(data.raw["gui-style"].default.snos_background)
snos_error_background.graphical_set.tint={1.0, 0.0, 0.0}
data.raw["gui-style"].default.snos_error_background = snos_error_background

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
data.raw["gui-style"].default.snos_status_label = {
	type = "label_style",
	font = "snos-default"
}
local function make_app_button(filename)
	return {
		type = "composition",
		corner_size = 6,
		filename = filename,
		position = {0,0},
		scale = 1
	}
end
data.raw["gui-style"].default.snos_app_button = {
	type = "button_style",
	font = "snos-default",
	width = 120,
	height = 20,
	default_font_color = {1,1,1},
	hovered_font_color = {0.75, 0.9, 0.75},
	clicked_font_color = {0.9, 1.0, 1.0},
	default_graphical_set = make_app_button("__snos__/graphics/button.png"),
	hovered_graphical_set = make_app_button("__snos__/graphics/button_hovered.png"),
	clicked_graphical_set = make_app_button("__snos__/graphics/button_clicked.png")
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
		filename = "__snos__/graphics/bar_border.png",
		tint={0.1, 0.1, 0.1},
		position = {0,0},
		corner_size = 1,
		scale = 1
	}
}
data.raw["gui-style"].default.snos_line = {
	type = "line_style",
	border = {
		scale = 1,
		border_width = 1,
		horizontal_line = {
			filename = "__snos__/graphics/white.png",
			size = 1,
		}
	}
}

local function make_vertical_scroll(tint)
	return {
		type = "composition",
		filename = "__snos__/graphics/scroll_thumb.png",
		width = 4,
		height = 32,
		scale = 1,
		center_tiling_horizontal = false,
		center_tiling_vertical = true,
		stretch_monolith_image_to_size = false,
		tint = tint,
		top_border = 4,
		bottom_border = 4,
	}
end
data.raw["gui-style"].default.snos_home_background = {
	type = "scroll_pane_style",
	width = 160,
	height = 240,
	padding = 4,
	vertical_flow_style = {
		type = "vertical_flow_style",
		vertical_spacing = 4,
		horizontal_align = "left",
		vertical_align = "top",
	},
	-- never scrolls horizontally
	vertical_scrollbar_style = {
		type = "vertical_scrollbar_style",
		width = 4,
		background_graphical_set = {
			type = "composition",
			filename = "__snos__/graphics/scroll_background.png",
			width = 4,
			height = 240,
			scale = 1,
			center_tiling_horizontal = false,
			center_tiling_vertical = true,
			stretch_monolith_image_to_size = false,
			top_border = 4,
			bottom_border = 4,
		},
		thumb_button_style = {
			type = "button_style",
			left_click_sound = {},
			width = 4,
			default_graphical_set = make_vertical_scroll({1,1,1}),
			hovered_graphical_set = make_vertical_scroll({1,0.75,0.75}),
			clicked_graphical_set = make_vertical_scroll({1,0.9,0.9}),
		}
	}
}
data.raw["gui-style"].default.snos_home_grid = {
	type = "table_style",
	horizontal_spacing = 6,
	vertical_spacing = 6,
	cell_padding = 0,
	top_cell_padding = 2,
	bottom_cell_padding = 2,
	left_cell_padding = 0,
	right_cell_padding = 0,
	column_widths = {width=48}
}
data.raw["gui-style"].default.snos_home_app_button = {
	type = "button_style",
	size = 48,
	horizontal_align = "center",
	vertical_align = "center",
	default_graphical_set = {
		type = "none"
	},
	hovered_graphical_set = {
		type = "none"
	},
	clicked_graphical_set = {
		type = "none"
	}
}
data.raw["gui-style"].default.snos_app_label = {
	type = "label_style",
	font = "snos-default",
	font_color = {0.75, 1.0, 0.75},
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
		name = "snos-default",
		from = "default-mono",
		size = 10
	},
})

-------------------------------------------------------------------------- Sprites

data:extend({
	{
		type = "sprite",
		name = "snos_logo",
		filename = "__snos__/graphics/logo_white.png",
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
	},
	{
		type = "sprite",
		name = "snos_cookie",
		filename = "__snos__/graphics/cookie.png",
		size = 24
	},
})

for suffix,tint in pairs(boot_sequence.foreground_colors) do
	data:extend({
		{
			type = "sprite",
			name = "snos_logo_"..suffix,
			filename = "__snos__/graphics/logo_white.png",
			size = 80,
			tint = tint
		}
	})
end

for app_name,_ in pairs(app_names) do
	data:extend({
		{
			type = "sprite",
			name = app_name.."_icon",
			filename = "__snos__/graphics/"..app_name.."/icon.png",
			size = 48
		},
		{
			type = "sprite",
			name = app_name.."_hovered",
			filename = "__snos__/graphics/"..app_name.."/icon_hovered.png",
			size = 48
		},
		{
			type = "sprite",
			name = app_name.."_clicked",
			filename = "__snos__/graphics/"..app_name.."/icon_clicked.png",
			size = 48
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
	},
	{
		type = "sound",
		name = "snos_cookie",
		priority = 1,
		filename = "__snos__/sounds/cookie.ogg",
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
