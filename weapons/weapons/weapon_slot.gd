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
	

func swap_weapon(index: int) -> void:
	if index < 0 or index > get_child_count() - 1:
		return
	active_index = index
