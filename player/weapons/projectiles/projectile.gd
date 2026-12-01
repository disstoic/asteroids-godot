extends Area2D

class_name Projectile 

@export var speed := 600.0
@export var damage := 1.0
@export var radius := 5.0
@export var color := Color.RED
@export var knockback := 100.0

func _ready() -> void:
	draw.connect(_on_draw)
	body_entered.connect(_on_body_entered)
	$VisibleOnScreenNotifier2D.screen_exited.connect(_on_visible_on_screen_notifier_2d_screen_exited)

func _physics_process(delta: float) -> void:
	global_position += global_transform.x * delta * speed

func _on_draw() -> void:
	draw_circle(Vector2.ZERO, radius, color) # Replace with function body.

func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	queue_free()

func _on_body_entered(body: Node2D) -> void:
	hit_body(body)
	after_hit()

func hit_body(body:Node2D) -> void:
	if body.has_method("take_damage"):
		var impulse = knockback * global_transform.x
		body.take_damage(damage, impulse)

func after_hit() -> void:
	queue_free()
