extends Area2D

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		print("You died")
		body.get_node("HealthComponent").health_change(1e4)
