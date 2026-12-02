class_name Weapon
extends Node2D

@export var cooldown := 1.0
@export var projectile: PackedScene

func shoot() -> void:
	if onCooldown(): 
		print($CooldownTimer.time_left)
		return
	
	var shot = projectile.instantiate()
	get_tree().current_scene.add_child(shot)
	shot.global_transform = global_transform
	$CooldownTimer.start(cooldown)

func onCooldown() -> bool:
	return not $CooldownTimer.is_stopped()
