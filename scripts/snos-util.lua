local snos_util = {}

function snos_util.play_phone_sound(player, sound_path)
	player.play_sound{path=sound_path}
	player.surface.play_sound{path=sound_path, position=player.position, volume_modifier=0.2, override_sound_type="game-effect"}
end

function snos_util.get_cookies(player, count)
	local player_cookies = storage.cookies[player.index]
	player_cookies = player_cookies + count
	snos_util.play_phone_sound(player, "snos_cookie")
end

return snos_util
