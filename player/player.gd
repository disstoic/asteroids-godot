extends Area2D

signal hit

@export var speed = 600 # How fast the player will move (pixels/sec).

@export var main_weapon_scene: PackedScene

@onready var primary_weapon: WeaponSlot = $PrimarySlot
@onready var secondary_weapon: WeaponSlot = $SecondarySlot

var screen_size # Size of the game window.
var move_distance = 1
enum state {
	IDLE,
	RAMPING,
	FULL
}
var player_state: state = state.IDLE


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$AnimatedSprite2D.play("idle")
	screen_size = get_viewport_rect().size
	
	
func start(pos):
	position = pos
	show()
	$CollisionShape2D.set_deferred("disabled",false)
	

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	
	# ============ PLAYER MOVEMENT ============
	var velocity = Vector2.ZERO;
	if Input.is_action_pressed("move_down"):
		velocity.y += move_distance
	if Input.is_action_pressed("move_left"):
		velocity.x -= move_distance	
	if Input.is_action_pressed("move_right"):
		velocity.x += move_distance	
	if Input.is_action_pressed("move_up"):
		velocity.y -= move_distance	

	if velocity.length() > 0:
		velocity = velocity.normalized() * speed
		if player_state == state.IDLE:
			set_state(state.RAMPING)
	else:
		if player_state != state.IDLE: 
			set_state(state.IDLE)
		
	position += velocity * delta
	position = position.clamp(Vector2.ZERO, screen_size) #stops from leaving the screen
	
	
	# ============ WEAPONS MACHANICS ============
	if Input.is_action_just_pressed("fire_main_weapon"):	
		primary_weapon.shoot()
		
	if Input.is_action_just_pressed("fire_secondary_weapon"):
		secondary_weapon.shoot()
		
	if Input.is_action_just_pressed("main_weapon_swap_1"):
		primary_weapon.swap_weapon(0)
	
	if Input.is_action_just_pressed("main_weapon_swap_2"):
		primary_weapon.swap_weapon(1)
	
	

func _on_animated_sprite_2d_animation_finished() -> void:
	match player_state:
		state.RAMPING: 
			set_state(state.FULL)
		state.IDLE:
			$AnimatedSprite2D.play("idle")	
			

func equip_weapon(weapon_slot: int, weapon_scene:PackedScene) ->  void:
	if weapon_slot == 1:
		primary_weapon.equip(weapon_scene)
	else:
		if weapon_slot == 2:
			secondary_weapon.equip(weapon_scene)
	


func set_state(new_state: state) -> void:
	#I don't like the way the thrust animation is implemented. 
	#Idle is the only annimation that is playes explicitly outside of set_state method
	#while full state is triggered after ramp_up animation finishes.
	if new_state == player_state: 
		return
		
	if new_state == state.IDLE:
		$AnimatedSprite2D.play_backwards("ramp_up")
	if new_state == state.RAMPING:
		$AnimatedSprite2D.play("ramp_up")
	if new_state == state.FULL:
		$AnimatedSprite2D.play("full")

	player_state = new_state
	

func _on_body_entered(_body: Node2D) -> void:
	hide() # Player disappears after being hit.
	hit.emit()
	# Must be deferred as we can't change physics properties on a physics callback.
	$CollisionShape2D.set_deferred("disabled", true)
