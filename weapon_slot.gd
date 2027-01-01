class_name WeaponSlot
extends Node2D

var next_shot_index := 0

func shoot() ->  void:
	var weapon = get_child(next_shot_index)
	if weapon.can_shoot():
		weapon.shoot()
		next_shot_index = (next_shot_index + 1) % get_child_count()


func equip(weapon_scene: PackedScene) -> void:
	for old:Weapon in get_children():
		var weapon := weapon_scene.instantiate() as Weapon
		weapon.transform = old.transform  # keep the muzzle position
		remove_child(old)                 # so it can't fire again this frame
		old.queue_free()
		add_child(weapon)
	
	
