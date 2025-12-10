local snos_util = require("scripts.snos-util")

local updeer = {
}

-------------------------------------------------------------------------- GUI

function updeer.open_app(player)
end

-------------------------------------------------------------------------- Setup

function updeer.init_player_storage(player_index)
  if not storage.updeer[player_index] then
    storage.updeer[player_index] = {
      hi_score = 0,
      game_state = nil -- to be filled when game is started
    }
  end
end

-------------------------------------------------------------------------- Updating

function updeer.on_gui_click(event)
end

function updeer.tick_app(player, tick)
end

return updeer