extends Node

@export var asteroid_scene: PackedScene
var score

func _ready():
	new_game()

func _on_player_hit() -> void:
	pass # Replace with function body.


func game_over() -> void:
	$MobTimer.stop()
	
func new_game() -> void: 
	$Player.start($StartPosition.position)
	$StartTimer.start()


func _on_start_timer_timeout() -> void:
	$EnemyTimer.start()


func _on_enemy_timer_timeout() -> void:
	# init the enemy scene
	var asteroid = asteroid_scene.instantiate()
	
	var asteroid_spawn_location = $EnemyPath/EnemyLocation
	asteroid_spawn_location.progress_ratio = randf()
	
	asteroid.position = asteroid_spawn_location.position
	
	#create a direction perpendicular to edges.
	var direction = asteroid_spawn_location.rotation * PI / 2
	
	#add some randomness to direction
	direction = randf_range(-PI/4, PI/4)
	asteroid.rotation = direction
	
	# Choose the velocity for the mob.
	var velocity = Vector2(randf_range(150.0, 250.0), 0.0)
	asteroid.linear_velocity = velocity.rotated(direction)
	
	add_child(asteroid)
	
	
