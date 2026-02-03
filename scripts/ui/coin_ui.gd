extends Control

@onready var label: Label = $Label

func _ready() -> void:
	label.text = str(GameManager.coin_count)
	GameManager.coin_changed.connect(update_coin)

func update_coin():
	label.text = str(GameManager.coin_count)
