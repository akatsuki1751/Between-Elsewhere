extends TextureProgressBar

func _ready() -> void:
	EventBus.subscribe("stamina_changed", update_stamina)

func update_stamina(cur, max_stamina):
	value = cur * 100 / max_stamina
