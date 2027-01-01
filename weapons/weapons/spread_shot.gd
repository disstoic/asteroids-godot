extends Weapon
class_name SpreadShot

var numer_of_projectiles = 4

func shoot() -> void:
	if !can_shoot():
		return
		
	var spread_angle = (180.0/numer_of_projectiles)
	
	for i:int in numer_of_projectiles:
		ammo -= 1 #todo: check ammo befor loop or decide if you gonna allow usinng only partial shots.
		var shot = projectile.instantiate() as Node2D
		get_tree().current_scene.add_child(shot)
		shot.global_transform = global_transform
		var angle = (i - (numer_of_projectiles - 1) / 2.0) * spread_angle
		shot.rotate(deg_to_rad(angle))
		
	
	$CooldownTimer.start(cooldown)
	
	
