extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var tween = get_tree().create_tween()
	tween.tween_property($Sprite2D, "scale", Vector2(1.3, 1.3), 0.6)
	tween.tween_property($Sprite2D, "scale", Vector2(1.6, 1.6), 0.6)
	tween.tween_property($Sprite2D, "scale", Vector2(1,1), 0.6)
	tween.tween_property($Sprite2D, "scale", Vector2(1.3, 1.3), 0.6)
	tween.tween_property($Sprite2D, "scale", Vector2(1.6, 1.6), 0.6)
	tween.tween_property($Sprite2D, "scale", Vector2(1,1), 0.6)
	tween.tween_callback($Sprite2D.queue_free)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
