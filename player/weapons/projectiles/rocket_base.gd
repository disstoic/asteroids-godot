extends Projectile

@export var rocket_explosion_scene: PackedScene

func _on_draw() -> void:
	pass

func hit_body(_body:Node2D) -> void:
	explode()
	
func explode() -> void:
	var explosion: RocketExplosion  = rocket_explosion_scene.instantiate()
	explosion.global_position = global_position
	get_parent().add_child.call_deferred(explosion)
	
	
