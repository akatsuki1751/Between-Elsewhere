extends CharacterBody2D

enum State {NORMAL, ROLL, HURT, DEAD}
var cur_state = State.NORMAL

var is_invincible:bool = false:
	set(value):
		is_invincible = value
		hurtbox.set_deferred("monitorable", not value)

const SPEED = 100.0
const ROLL_SPEED = 100.0
const JUMP_VELOCITY = -300.0

const ROLL_COST = 10
const JUMP_COST = 6

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var hurtbox: HurtboxComponent = $HurtboxComponent
@onready var stamina: StaminaComponent = $StaminaComponent

func _ready() -> void:
	add_to_group("player")
	$HealthComponent.died.connect(_on_die)
	hurtbox.hit_taken.connect(_on_hit_taken)	

func _physics_process(delta: float) -> void:
	# Add the gravity anytime anywhere
	if not is_on_floor():
		velocity += get_gravity() * delta

	# FSM
	match cur_state:
		State.NORMAL:
			handle_normal_state()
		State.HURT:
			handle_hurt_state()
		State.DEAD:
			handle_dead_state()
		State.ROLL:
			handle_roll_state()
	
	move_and_slide()

#################### Finate State Machine Handlers ##################

func handle_normal_state() -> void:
	# roll
	if Input.is_action_just_pressed("rolling") and is_on_floor() and stamina.can_do(ROLL_COST):
		stamina.consume_stamina(ROLL_COST)
		cur_state = State.ROLL
		return

	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor() and stamina.can_do(JUMP_COST):
		stamina.consume_stamina(JUMP_COST)
		velocity.y = JUMP_VELOCITY
	
	# Get the input direction
	# press nothing -- direction: 0
	# press move_right -- direction: 1
	# press move_left -- direction: -1
	var direction := Input.get_axis("move_left", "move_right")
	
	velocity.x = direction * SPEED if direction else move_toward(velocity.x, 0, SPEED)

	if direction != 0:
		animated_sprite.flip_h = direction < 0
	
	if not is_on_floor():
		animated_sprite.play("jump")
	elif abs(velocity.x) > 1:
		animated_sprite.play("run")
	else:
		animated_sprite.play("idle")

func handle_dead_state():
	animated_sprite.play("dead")
	# 停止角色控制
	set_process(false)
	set_physics_process(false)
	# 触发死亡 UI
	EventBus.push_event("player_died")

func handle_hurt_state() -> void:
	animated_sprite.play("hit")
	await get_tree().create_timer(0.2).timeout
	velocity = Vector2.ZERO
	is_invincible = false
	cur_state = State.NORMAL

func handle_roll_state() -> void:
	animated_sprite.play("roll")
	velocity = Vector2(
		(Input.get_axis("move_left", "move_right")) * ROLL_SPEED,
		velocity.y
	)
	is_invincible = true
	await animated_sprite.animation_finished
	is_invincible = false
	cur_state = State.NORMAL

#################### Signal Handlers #########################

func _on_die():
	cur_state = State.DEAD

func _on_hit_taken(attack: Attack):
	if is_invincible or cur_state == State.DEAD: return # 死人不会再受伤
	
	cur_state = State.HURT # 切换状态！
	is_invincible = true
	velocity = attack.direction * attack.knockback_force


################### Helper Functions #########################
