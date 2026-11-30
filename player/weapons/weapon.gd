extends RigidBody2D

@export var speed := 600.0
@export var radius := 5.0
@export var color := Color.RED
@export var damage := 1.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	var collision = move_and_collide(global_transform.x * speed * delta)
	if collision:
		_on_hit(collision.get_collider())
	
func _on_draw() -> void:
	draw_circle(Vector2.ZERO, radius, color)


func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	queue_free()
	
func _on_hit(body: Node) -> void:
	print("hit: ", body.name)
	if body.has_method("take_damage"):
		body.take_damage(damage)
		queue_free()
