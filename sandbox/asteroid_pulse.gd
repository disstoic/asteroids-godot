extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#$AnimationPlayer.play("asteroid_pulse")
	pass

func _unhandled_input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("ui_accept"):
		#$AnimationPlayer.seek(0.0, true, false)
		$AnimationPlayer.stop()
	pass

func print_peak_message() -> void:
	print("It's so ig now! that's what she said")
