class_name RocketExplosion
extends Area2D

@export var radius: float =  400.0
@export var damage: float =  50.0
@export var knockback:float = 400.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var shape = CircleShape2D.new()
	shape.radius = radius
	$CollisionShape2D.shape = shape
	
	await get_tree().physics_frame
	
	for body in get_overlapping_bodies():
		if body.has_method("take_damage"):
			var direction :=  global_position.direction_to(body.global_position)
			var impulse = knockback * direction
			body.take_damage(damage, impulse)
	after_blast()
	
func after_blast():
	queue_free()


func _on_draw() -> void:
	draw_circle(Vector2.ZERO, radius, Color.WEB_MAROON)
