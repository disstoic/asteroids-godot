class_name WeaponSlot
extends Node2D

var next_shot_index := 0
var active_index := 0
@export var swappable:  bool = false

func shoot() ->  void:
	if swappable:
		var weapon = get_child(active_index)
		if weapon.can_shoot():
			weapon.shoot()
	else:	
		#TODO:: this logic is for alternating rocket launchinng, but rockt launcher will probabbly be swappable too in the future.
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
	

func swap_weapon(index: int) -> void:
	if index < 0 or index > get_child_count():
		return
	active_index = index
