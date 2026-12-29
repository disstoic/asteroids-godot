extends RigidBody2D

@export var max_health = 2.0

var health: float
var tween: Tween
var is_dying: = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	health = max_health
	$AnimatedSprite2D.play("move")

func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	queue_free()

func take_damage(damage: float, impulse: Vector2) -> void:
	if is_dying:
		return
		
	health -= damage
	if health > 0:
		flash_on_damage()
		get_knocked(impulse)
	else:
		kill_asteroid()


func get_knocked(impulse: Vector2) -> void:
	apply_central_impulse(impulse)

	
func flash_on_damage() -> void:
	if tween:
		tween.kill()
	tween = create_tween()
	tween.tween_property($AnimatedSprite2D, "modulate", Color(3,3,3), 0.05)
	tween.tween_property($AnimatedSprite2D, "modulate", Color.WHITE, 0.2)
	
		
func kill_asteroid() -> void:
	is_dying = true
	$CollisionShape2D.set_deferred("disabled", true)
	set_deferred("freeze", true)
	$AnimatedSprite2D.play('destroy')


func _on_animated_sprite_2d_animation_finished() -> void:
	if is_dying:
		queue_free()
