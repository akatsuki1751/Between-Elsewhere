class_name Attack
extends RefCounted

var attack_damage: float		# 攻击伤害
var knockback_force: float		# 击退力度
var direction: Vector2
var stun_time: float			# 攻击停顿

func _init(_dmg: float,  _dirctn:Vector2, _kb: float = 0.0, _stun: float = 0.0):
	attack_damage = _dmg
	direction = _dirctn
	knockback_force = _kb
	stun_time = _stun
