local boot_sequence = {
	background_colors = { -- tween frames are tinted green
		blank = {0.25, 0.25, 0.25},
		tween1 = {0.25, 0.5, 0.25},
		tween2 = {0.75, 1.0, 0.75},
		main = {1.0, 1.0, 1.0},
		tween3 = {0.1, 0.25, 0.1}
	},
	foreground_colors = { -- tween frames are tinted red
		blank = {0.25, 0.25, 0.25},
		tween1 = {0.1, 0.25, 0.25},
		tween2 = {0.0, 0.1, 0.0},
		main = {0.1, 0.1, 0.1},
		tween3 = {1.0, 0.75, 0.75},
	},
	color_sequence = {
		"blank", -- blank
		"tween1",
		"tween2",
		"main", -- load
		"main",
		"main",
		"main", -- done
		"tween2",
		"tween3",
	},
	-- frametimes = {
	-- 	20, -- blank
	-- 	4,
	-- 	4,
	-- 	20, -- load
	-- 	60,
	-- 	40,
	-- 	16, -- done
	-- 	4,
	-- 	4,
	-- },
	frametimes = {
		1, -- blank
		1,
		1,
		1, -- load
		1,
		1,
		1, -- done
		1,
		1,
	},
	progress = {
		0, -- blank
		0,
		0.01,
		0.1, -- load
		0.4,
		0.9,
		0.99, -- done
		1,
		1,
	},
	sound_frame = 7,
	last_frame = 9
}
assert(#boot_sequence.color_sequence == boot_sequence.last_frame)
assert(#boot_sequence.frametimes == boot_sequence.last_frame)
assert(#boot_sequence.progress == boot_sequence.last_frame)

return boot_sequence
