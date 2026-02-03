extends CharacterBody2D

var SPEED = 20
var direction = 1

enum State {BIRTH, PATROL, CHASE}
var cur_state = State.BIRTH

var player: Node2D = null

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	add_to_group("slim")
	cur_state = State.BIRTH
	animated_sprite.play("birth")
	animated_sprite.animation_finished.connect(_finish_birth_anime)

func _finish_birth_anime():
	if cur_state == State.BIRTH:
		cur_state = State.PATROL

func _physics_process(delta: float) -> void:
	match cur_state:
		State.BIRTH:
			velocity.x = 0
		State.PATROL:
			_patrol()
		State.CHASE:
			_chase()
	move_and_slide()



func _flip_direction():
	direction *= -1
	animated_sprite.flip_h = direction < 0

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body is TileMapLayer:
		_flip_direction()
	if body.is_in_group("player"):
		player = body
		cur_state = State.CHASE



func _patrol():
	if is_on_wall():
		_flip_direction()
	velocity.x = direction * SPEED
	animated_sprite.play("idle")
	
func _chase():
	if player:
		# 识别玩家在左还是在右：
		# 玩家的 x 减去 我的 x，如果是正数说明玩家在右，负数在左
		var dir_to_player = sign(player.global_position.x - global_position.x)
		velocity.x = dir_to_player * SPEED * 1.5
		# 改变史莱姆朝向
		animated_sprite.flip_h = dir_to_player < 0
	else:
		cur_state = State.PATROL # 玩家丢了就回去巡逻


func _on_area_2d_body_exited(body: Node2D) -> void:
	if body == player:
		player = null

############################## Attack #################################

var atk_damage := 10.0
var atk_kf := 150.0
var atk_stun := 1.5

func _on_hitbox_area_entered(area: Area2D) -> void:
	if area is HurtboxComponent and area.owner.is_in_group("player"):
		var opponent_hurtbox = area
		var atk_direction = _direction_gen(opponent_hurtbox.owner.global_position, global_position)
		print("attack direction %s" % str(atk_direction))
		var atk = Attack.new(atk_damage, atk_direction, atk_kf, atk_stun)
		opponent_hurtbox.damage(atk)	

func _direction_gen(opponent_pos: Vector2, my_pos: Vector2) -> Vector2:
	var attack_direction: Vector2
	attack_direction.x = opponent_pos.x - my_pos.x
	attack_direction.y = -1.0 * abs(attack_direction.x * 0.5773)
	return attack_direction.normalized()
