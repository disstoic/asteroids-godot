extends RigidBody2D

@export var max_health = 2.0

var health: float
var tween: Tween

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	health = max_health
	var mob_types = Array($AnimatedSprite2D.sprite_frames.get_animation_names())
	$AnimatedSprite2D.animation = mob_types.pick_random()
	$AnimatedSprite2D.play()

func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	queue_free()

func take_damage(damage: float, impulse: Vector2) -> void:
	if health > damage:
		health -= damage
		flash_on_damage()
		get_knocked(impulse)
	else:
		queue_free()

func get_knocked(impulse: Vector2) -> void:
	apply_central_impulse(impulse)
	
func flash_on_damage() -> void:
	if tween:
		tween.kill()
	tween = create_tween()
	tween.tween_property($AnimatedSprite2D, "modulate", Color(3,3,3), 0.05)
	tween.tween_property($AnimatedSprite2D, "modulate", Color.WHITE, 0.2)
	
	
