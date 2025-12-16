local snos_util = require("scripts.snos-util")

local qbot = {
	trivia_questions = {
		{
			localised_text = "snos-qbot.question_1",
			answers = {
				{type="item", name="parameter-2"},
				{type="item", name="parameter-3"},
				{type="item", name="parameter-4"},
				{type="item", name="parameter-5", correct=true},
			}
		},
		{
			localised_text = "snos-qbot.question_2",
			answers = {
				{type="key", localised_key="snos-qbot.answer_2a", correct=true},
				{type="key", localised_key="snos-qbot.answer_2b"},
				{type="key", localised_key="snos-qbot.answer_2c"},
				{type="key", localised_key="snos-qbot.answer_2d"},
			},
		},
		{
			localised_text = "snos-qbot.question_3",
			answers = {
				{type="key", localised_key="snos-qbot.answer_3a", correct=true},
				{type="key", localised_key="snos-qbot.answer_3b"},
				{type="key", localised_key="snos-qbot.answer_3c"},
				{type="key", localised_key="snos-qbot.answer_3d"},
			}
		},
		{
			localised_text = "snos-qbot.question_4",
			answers = {
				{type="key", localised_key="snos-qbot.answer_4a"},
				{type="key", localised_key="snos-qbot.answer_4b"},
				{type="key", localised_key="snos-qbot.answer_4c", correct=true},
				{type="key", localised_key="snos-qbot.answer_4d"},
			}
		},
		{
			localised_text = "snos-qbot.question_5",
			answers = {
				{type="key", localised_key="snos-qbot.answer_5a"},
				{type="key", localised_key="snos-qbot.answer_5b"},
				{type="key", localised_key="snos-qbot.answer_5c", correct=true},
				{type="key", localised_key="snos-qbot.answer_5d"},
			}
		},
		{
			localised_text = "snos-qbot.question_6",
			answers = {
				{type="key", localised_key="snos-qbot.answer_6a"},
				{type="key", localised_key="snos-qbot.answer_6b", correct=true},
				{type="key", localised_key="snos-qbot.answer_6c"},
				{type="key", localised_key="snos-qbot.answer_6d"},
			}
		}
	}
}

-------------------------------------------------------------------------- GUI

function qbot.open_app(player)

end

-------------------------------------------------------------------------- Setup

function qbot.init_player_storage(player_index)

end

-------------------------------------------------------------------------- Updating

function qbot.on_gui_click(event)

end

function qbot.tick_app(player, tick)

end

function qbot.tick_force(force, tick)

end

return qbot
