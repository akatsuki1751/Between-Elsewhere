extends Area2D
@onready var pickup_sound: AudioStreamPlayer2D = $pickupSound

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		# 1. 立即关闭碰撞和显示，给玩家“捡到了”的即时反馈
		set_deferred("monitoring", false) # 关闭 Area2D 检测
		visible = false # 让金币看不见
		GameManager.coin_update(1)
		
		# 2. 播放音效
		pickup_sound.play()
		
		# 3. 关键：等待音效播放完的信号
		await pickup_sound.finished
		
		# 4. 声音结束，这才真正从内存删除
		queue_free()
