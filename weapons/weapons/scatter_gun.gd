class_name SpreadGun
extends Weapon

var number_of_projectiles: int = 4

func shoot() -> void:
	if !can_shoot():
		return
		
	var spread_angle: float = 180.0/number_of_projectiles
	
	ammo -= number_of_projectiles
	for i in number_of_projectiles:
		var shot = projectile.instantiate() as Node2D
		get_tree().current_scene.add_child(shot)
		shot.global_transform = global_transform
		var angle = (i - (number_of_projectiles - 1) / 2.0) * spread_angle
		shot.rotate(deg_to_rad(angle))
		
	$CooldownTimer.start(cooldown)


func can_shoot() -> bool:
	if !super.can_shoot(): 
		return false
	return ammo >= number_of_projectiles
	
