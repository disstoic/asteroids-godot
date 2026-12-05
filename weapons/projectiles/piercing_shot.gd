extends Projectile

@export var pierce_count := 2

func after_hit() -> void:
	pierce_count -= 1
	if pierce_count <= 0:
		queue_free()
