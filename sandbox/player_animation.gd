extends Node2D

enum state {
	IDLE,
	RAMPING,
	FULL
}

var player_state: state = state.IDLE

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	set_state(state.IDLE)


func _unhandled_input(event: InputEvent) -> void:
	if Input.is_action_pressed("move_up"):
		if player_state != state.FULL:
			set_state(state.RAMPING)
	if Input.is_action_just_released("move_up"):
		set_state(state.IDLE)

func _on_animated_sprite_2d_animation_finished() -> void:
	match player_state:
		state.RAMPING: 
			set_state(state.FULL)
		state.IDLE:
			$AnimatedSprite2D.play("idle")	

func set_state(new_state: state) -> void:
	if not player_state:
		$AnimatedSprite2D.play("idle")
	if new_state == player_state: 
		return
		
	if new_state == state.IDLE:
		$AnimatedSprite2D.play_backwards("ramp_up")
	if new_state == state.RAMPING:
		$AnimatedSprite2D.play("ramp_up")
	if new_state == state.FULL:
		$AnimatedSprite2D.play("full")

	player_state = new_state
	
	
	
	
