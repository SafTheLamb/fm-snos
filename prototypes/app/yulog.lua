for i=1,6 do
	data:extend({
		{
			type = "sprite",
			name = "yule_log_frame"..i,
			filename = "__snos__/graphics/yulog/yule_log_frame"..i..".png",
			flags = {"gui", "trilinear-filtering"},
			width = 160,
			height = 200,
			scale = 1
		}
	})
end

data.raw["gui-style"].default.snos_yulog_animation = {
	type = "image_style",
	width = 160,
	height = 200,
	horizontal_align = "center",
	vertical_align = "center",
	stretch_image_to_widget_size = true
}
local snos_yulog_background = util.table.deepcopy(data.raw["gui-style"].default.snos_background)
snos_yulog_background.graphical_set.tint = {0.25, 0.15, 0.1}
data.raw["gui-style"].default.snos_yulog_background = snos_yulog_background
