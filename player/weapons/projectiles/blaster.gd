extends Area2D

@export var speed := 600.0
@export var radius := 5.0
@export var color := Color.SKY_BLUE
@export var damage := 1.0
@export var knockback := 100.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	global_position += global_transform.x * delta * speed


func _on_draw() -> void:
	draw_circle(Vector2.ZERO, radius, color) # Replace with function body.


func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	queue_free()


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		var impulse = knockback * global_transform.x
		body.take_damage(damage, impulse)
	
	queue_free()
