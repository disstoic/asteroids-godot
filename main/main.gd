extends Node

@export var asteroid_scene: PackedScene
@export var PLAYER: PackedScene

var ENEMY_SPAWN_TIME = 2.0

var score
var player

func _ready():
	new_game()

func _on_player_hit() -> void:
	game_over()

func game_over() -> void:
	$EnemyTimer.stop()
	new_game.call_deferred()
	
func new_game() -> void: 
	if player == null:
		player = PLAYER.instantiate()
		player.start($StartPosition.position)
		player.connect("shoot", _on_player_shoot)
		player.connect("hit", _on_player_hit)
		add_child(player)
	else:
		player.start($StartPosition.position)
	$StartTimer.start()


func _on_start_timer_timeout() -> void:
	$EnemyTimer.start(ENEMY_SPAWN_TIME)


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
	
	
func _on_player_shoot(projectile:  Node2D, spawn_transform: Transform2D) -> void:
	add_child(projectile)
	projectile.global_transform = spawn_transform
