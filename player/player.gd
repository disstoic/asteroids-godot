extends Area2D

signal hit

@export var speed = 600 # How fast the player will move (pixels/sec).

var screen_size # Size of the game window.
var move_distance = 1
var state = "idle"


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	screen_size = get_viewport_rect().size

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var velocity = Vector2.ZERO;
	if Input.is_action_pressed("move_down"):
		velocity.y += move_distance
	if Input.is_action_pressed("move_left"):
		velocity.x -= move_distance	
	if Input.is_action_pressed("move_right"):
		velocity.x += move_distance	
	if Input.is_action_pressed("move_up"):
		velocity.y -= move_distance	
	
	if Input.is_action_just_pressed("shoot"):	
		$MainWeapon.shoot()
		
	if Input.is_action_just_pressed("skill_shot_1"):
		# TODO:: maybe not the best implementation of firing alternating rockets.
		if($LeftRocketLauncher.is_on_cooldown()):
			$RightRocketLauncher.shoot()
		else:
			$LeftRocketLauncher.shoot()

	if velocity.length() > 0:
		velocity = velocity.normalized() * speed
		if state == "idle":
			$AnimatedSprite2D.play()
		state = "moving"
	else:
		$AnimatedSprite2D.stop()
		state = "idle"
		
	position += velocity * delta
	position = position.clamp(Vector2.ZERO, screen_size) #stops from leaving the screen
	
func start(pos):
	position = pos
	show()
	$CollisionShape2D.set_deferred("disabled",false)


func _on_body_entered(_body: Node2D) -> void:
	hide() # Player disappears after being hit.
	hit.emit()
	# Must be deferred as we can't change physics properties on a physics callback.
	$CollisionShape2D.set_deferred("disabled", true)
