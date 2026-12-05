class_name RocketExplosion
extends Area2D

@export var radius :=  400.0
@export var damage :=  50.0
@export var knockback := 20.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	print("Rocket ready")
	var shape = CircleShape2D.new()
	shape.radius = radius
	$CollisionShape2D.shape = shape
	
	await get_tree().physics_frame
	
	for body in get_overlapping_bodies():
		print(body.name + "in blast radius")
		if body.has_method("take_damage"):
			var impulse = knockback * global_transform.x
			body.take_damage(damage, impulse)
	after_blast()
	
func after_blast():
	queue_free()


func _on_draw() -> void:
	draw_circle(Vector2.ZERO, radius, Color.WEB_MAROON)
