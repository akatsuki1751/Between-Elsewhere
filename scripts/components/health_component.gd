extends Node
class_name HealthComponent

signal died

@export var max_health: float = 40
var health:float

func _ready() -> void:
	health = max_health
	await get_tree().process_frame
	EventBus.push_event("health_changed", [health, max_health], owner)

func health_change(damage: float):
	health -= damage
	EventBus.push_event("health_changed", [health, max_health], owner)
	if health <= 0:
		died.emit()
