extends Projectile

@export var blast_radius := 10.0
@export var explosion_aoe: PackedScene

func _on_draw() -> void:
	pass

func hit_body(body:Node2D) -> void:
	explode()
	
func explode() -> void:
	var blast: Explosion_aoe  = explosion_aoe.instantiate()
	blast.global_position = global_position
	blast.radius = radius
	get_parent().add_child.call_deferred(blast)
	
	
