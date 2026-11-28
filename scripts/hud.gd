extends Control

var rescued := 0
var total_cats := 3

@onready var score_label: Label = $ScoreLabel
@onready var message_label: Label = $MessageLabel

func _ready() -> void:
	add_to_group("hud")
	_update_score()

func rescued_cat() -> void:
	rescued += 1
	_update_score()
	if rescued >= total_cats:
		show_message("All cats rescued — thank you!")
	else:
		show_message("Cat delivered safely!")

func _update_score() -> void:
	score_label.text = "Cats rescued: %d / %d" % [rescued, total_cats]

func show_message(text: String) -> void:
	message_label.text = text
