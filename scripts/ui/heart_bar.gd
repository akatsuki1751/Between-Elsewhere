extends HBoxContainer

func _ready() -> void:
	EventBus.subscribe("health_changed", update_hearts, %Player)

func update_hearts(current_health: float, max_heart: float):
	var heart_count = int(max_heart / 10)
	var active_hearts = ceil(current_health / 10)
	var actual_node = get_child_count()
	
	for i in actual_node:
		var heart: TextureRect = get_child(i)
		if i < active_hearts:
			heart.modulate = Color.WHITE 
		elif i < heart_count:
			heart.modulate = Color(0.2, 0.2, 0.2, 0.5) 
		else:
			heart.modulate.a = 0
