extends Node

signal coin_changed

var coin_count = 0:
	set(value):
		coin_count = value
		coin_changed.emit()

func coin_update(value: int):
	coin_count += value

func _on_death_ui_finished():
	print("reloading now!!!")
	get_tree().reload_current_scene()
