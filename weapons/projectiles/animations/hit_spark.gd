extends Node2D

const DURATION := 0.2
const START_SCALE := 0.2
const END_SCALE := 1.2

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Spark.scale = Vector2.ONE * START_SCALE
	$Spark.rotation = randf() * TAU
	var tween := create_tween()
	tween.tween_property($Spark, 'scale', Vector2.ONE * END_SCALE, DURATION)
	tween.tween_property($Spark, 'modulate:a', 0.0, DURATION)
	tween.finished.connect(queue_free)
