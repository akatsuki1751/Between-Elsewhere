# Stamina Component
extends Node
class_name StaminaComponent

@export var max_stamina: float
@export var regen_rate: float
var stamina: float:
	set(value):
		var clamped = clamp(value, 0.0, max_stamina)
		if abs(clamped - stamina) > 0.01:  # 阈值优化：变化 >1% 时才通知
			stamina = clamped
			_notify_stamina_changed()
		else:
			stamina = clamped

func _ready() -> void:
	await get_tree().process_frame
	stamina = max_stamina

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	stamina = min(max_stamina, stamina + regen_rate*delta)

# 做出动作时，用这个判断，如果精力不够，则无法响应那个动作
func can_do(cost: float) -> bool:
	return stamina >= cost
	
func consume_stamina(cost: float):
	stamina = max(0.0, stamina - cost)

func _notify_stamina_changed():
	EventBus.push_event(
		"stamina_changed", 
		[stamina, max_stamina]
	)
