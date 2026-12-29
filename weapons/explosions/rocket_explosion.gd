class_name RocketExplosion
extends Area2D

const ART_RADIUS := 126.5   # explosion_sheet, largest frame, outline included
const RING_RADIUS := 120.5  # shockwave_ring.svg, outer edge
const RING_TIME := 0.4

@export var radius: float =  200.0
@export var damage: float =  50.0
@export var knockback:float = 400.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Sprite2D.scale = Vector2.ONE * (radius / ART_RADIUS)
	$CollisionShape2D.shape.radius = radius
	
	$AnimationPlayer.play("explode")
	_play_ring()
	await get_tree().physics_frame
	
	for body in get_overlapping_bodies():
		if body.has_method("take_damage"):
			var direction :=  global_position.direction_to(body.global_position)
			var impulse = knockback * direction
			body.take_damage(damage, impulse)
	
func after_blast():
	queue_free()
	
	
func _play_ring() -> void:
	var full_scale := radius / RING_RADIUS
	$Ring.scale = Vector2.ONE * full_scale * 0.2
	var tween := create_tween().set_parallel(true)   # both properties at once
	tween.tween_property($Ring, "scale", Vector2.ONE * full_scale, RING_TIME) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property($Ring, "modulate:a", 0.0, RING_TIME)


func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if anim_name == "explode":
		after_blast()
