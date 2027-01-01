class_name Weapon
extends Node2D

@export var cooldown: float = 0.2
@export var projectile: PackedScene
@export var ammo: int = 99

func shoot() -> void:
	if !can_shoot():
		return
	
	ammo -= 1
	var shot = projectile.instantiate()
	get_tree().current_scene.add_child(shot)
	shot.global_transform = global_transform
	$CooldownTimer.start(cooldown)

func is_on_cooldown() -> bool:
	return not $CooldownTimer.is_stopped()
	

func can_shoot() -> bool:
	return ammo > 0 and not is_on_cooldown()
