extends Projectile

@export var rocket_explosion_scene: PackedScene
@export var blast_damage: float = 20.0
@export var blast_radius: float = 400.0

func _on_draw() -> void:
	pass

func hit_body(_body:Node2D) -> void:
	explode()
	
func explode() -> void:
	var explosion: RocketExplosion  = rocket_explosion_scene.instantiate()
	explosion.global_position = global_position
	explosion.radius = blast_radius
	explosion.damage = blast_damage
	explosion.knockback = knockback
	get_parent().add_child.call_deferred(explosion)
	
	
	
