# DeathUI.gd
extends Control

@export var fade_duration: float = 0.8  # 淡入/淡出时间
@export var hold_time: float = 3.0      # 显示停留时间

signal death_ui_finished

func _ready():
	hide()  # 启动时隐藏
	modulate.a = 0  # 确保初始透明
	EventBus.subscribe("player_died", show_death_screen)
	death_ui_finished.connect(GameManager._on_death_ui_finished)

# 调用此方法触发死亡动画
func show_death_screen():
	if visible: return  # 防止重复触发
	
	show()
	modulate.a = 0
	
	var tween = create_tween()			# 创建 Tween（Godot 4.x 语法）
	
	tween.parallel().tween_callback($AudioStreamPlayer2D.play)
	tween.parallel().tween_property(self, "modulate:a", 1.0, fade_duration)
	tween.tween_interval(hold_time)
	
	tween.tween_property(self, "modulate:a", 0.0, fade_duration)
	tween.tween_interval(1)
	tween.tween_callback(_on_death_animation_finished)

func _on_death_animation_finished():
	hide()
	print("ready to reload!!!")
	death_ui_finished.emit()
