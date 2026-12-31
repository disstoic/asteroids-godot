class_name WeaponSlot
extends Node2D

func shoot() ->  void:
	for weapon:Weapon in get_children():
		if weapon.can_shoot():
			weapon.shoot()


func equip(weapon_scene: PackedScene) -> void:
	for old:Weapon in get_children():
		var weapon := weapon_scene.instantiate() as Weapon
		weapon.transform = old.transform  # keep the muzzle position
		remove_child(old)                 # so it can't fire again this frame
		old.queue_free()
		add_child(weapon)
	
	
