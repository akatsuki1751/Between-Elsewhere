# HurtboxComponent
class_name HurtboxComponent
extends Area2D

signal hit_taken(atk)
@export var health_component: HealthComponent

func damage(atk: Attack):
	if health_component:
		health_component.health_change(atk.attack_damage)
	hit_taken.emit(atk)
