extends Area2D

class_name Projectile 

@export var speed := 600.0
@export var damage := 1.0
@export var radius := 5.0
@export var color := Color.RED
@export var knockback := 100.0

@export var hit_spark_scene: PackedScene

func _ready() -> void:
	draw.connect(_on_draw)
	body_entered.connect(_on_body_entered)
	$VisibleOnScreenNotifier2D.screen_exited.connect(_on_visible_on_screen_notifier_2d_screen_exited)

func _physics_process(delta: float) -> void:
	global_position += global_transform.x * delta * speed

func _on_draw() -> void:
	draw_circle(Vector2.ZERO, radius, color)
	
func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	queue_free()

func _on_body_entered(body: Node2D) -> void:
	hit_body(body)
	after_hit()

func hit_body(body:Node2D) -> void:
	spawn_spark()
	if body.has_method("take_damage"):
		var impulse = knockback * global_transform.x
		body.take_damage(damage, impulse)

func after_hit() -> void:
	queue_free()
	

func spawn_spark() -> void: 
	if hit_spark_scene == null:
		return
	var spark := hit_spark_scene.instantiate() as Node2D
	get_parent().add_child(spark)
	spark.global_position = global_position
