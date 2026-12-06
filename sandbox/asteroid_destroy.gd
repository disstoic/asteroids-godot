extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	$AnimatedSprite2D.play("destroy")
	#queue_free()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_animated_sprite_2d_animation_looped() -> void:
	print("loop")


func _on_animated_sprite_2d_animation_finished() -> void:
	print("finished")


func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	pass # Replace with function body.
