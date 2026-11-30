extends RigidBody2D

@export var max_health = 2

var health
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	health = max_health
	var mob_types = Array($AnimatedSprite2D.sprite_frames.get_animation_names())
	$AnimatedSprite2D.animation = mob_types.pick_random()
	$AnimatedSprite2D.play()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	queue_free()

func take_damage(damage: float, impulse: Vector2) -> void:
	if health > damage:
		health -= damage
		get_knocked(impulse)
	else:
		queue_free()

func get_knocked(impulse: Vector2) -> void:
	apply_central_impulse(impulse)
