extends Node
@onready var health_component: HealthComponent = $"../../HealthComponent"
var pre_hp

func _ready() -> void:
	pre_hp = health_component.health
	print(pre_hp)
	
func _process(delta: float):
	if pre_hp != health_component.health:
		pre_hp = health_component.health
		print(pre_hp)
