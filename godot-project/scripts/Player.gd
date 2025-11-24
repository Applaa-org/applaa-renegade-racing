extends CharacterBody2D
class_name PlayerVehicle

@export var vehicle_data: VehicleData
@export var max_speed: float = 800.0
@export var acceleration: float = 200.0
@export var nitro_power: float = 1.5
@export var jump_power: float = 400.0
@export var rotation_speed: float = 2.0

var current_speed: float = 0.0
var nitro_amount: float = 100.0
var is_nitro_active: bool = false
var is_shielded: bool = false
var coin_multiplier: float = 1.0
var speed_multiplier: float = 1.0
var jump_multiplier: float = 1.0

var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
var is_grounded: bool = false
var rotation_angle: float = 0.0

@onready var sprite = $Sprite2D
@onready var collision_shape = $CollisionShape2D
@onready var nitro_particles = $NitroParticles
@onready var shield_effect = $ShieldEffect
@onready var magnet_area = $MagnetArea

signal coin_collected(value: int)
signal stunt_performed(stunt_type: String)
signal crash_occurred()

func _ready():
	if vehicle_data:
		apply_vehicle_data()
	
	# Connect signals
	if magnet_area:
		magnet_area.body_entered.connect(_on_coin_entered_magnet_range)

func apply_vehicle_data():
	if vehicle_data:
		max_speed = vehicle_data.speed * 100
		acceleration = vehicle_data.acceleration * 150
		nitro_power = vehicle_data.nitro_power
		
		# Apply visual theme
		apply_vehicle_theme(vehicle_data.theme)

func apply_vehicle_theme(theme: String):
	match theme:
		"fire":
			sprite.modulate = Color.FIREBRICK
			if nitro_particles:
				nitro_particles.modulate = Color.ORANGE_RED
		"police":
			sprite.modulate = Color.ROYAL_BLUE
			if nitro_particles:
				nitro_particles.modulate = Color.BLUE
		"dragon":
			sprite.modulate = Color.DARK_GREEN
			if nitro_particles:
				nitro_particles.modulate = Color.GREEN
		"tech":
			sprite.modulate = Color.CYAN
			if nitro_particles:
				nitro_particles.modulate = Color.CYAN
		"neon":
			sprite.modulate = Color.MAGENTA
			if nitro_particles:
				nitro_particles.modulate = Color.MAGENTA

func _physics_process(delta):
	# Apply gravity
	if not is_grounded:
		velocity.y += gravity * delta
	
	# Handle input
	handle_input(delta)
	
	# Update rotation based on velocity
	if velocity.x != 0:
		rotation_angle = velocity.x * 0.001
		rotation = rotation_angle
	
	# Move and slide
	move_and_slide()
	
	# Update grounded state
	check_grounded()
	
	# Update nitro particles
	update_nitro_effect()

func handle_input(delta):
	# Horizontal movement
	var direction = 0
	if Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A):
		direction = -1
	elif Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D):
		direction = 1
	
	# Apply acceleration
	if direction != 0:
		current_speed += acceleration * direction * delta
		current_speed = clamp(current_speed, -max_speed, max_speed)
	else:
		# Apply friction
		current_speed *= 0.95
	
	# Apply speed multipliers
	var final_speed = current_speed * speed_multiplier
	velocity.x = final_speed
	
	# Nitro boost
	if (Input.is_key_pressed(KEY_SPACE) or Input.is_action_just_pressed("nitro")) and nitro_amount > 0:
		activate_nitro()
	
	# Jump
	if (Input.is_key_pressed(KEY_UP) or Input.is_key_pressed(KEY_W)) and is_grounded:
		jump()
	
	# Brake
	if Input.is_key_pressed(KEY_DOWN) or Input.is_key_pressed(KEY_S):
		current_speed *= 0.9

func jump():
	velocity.y = -jump_power * jump_multiplier
	is_grounded = false
	stunt_performed.emit("jump")

func activate_nitro():
	if not is_nitro_active and nitro_amount > 0:
		is_nitro_active = true
		speed_multiplier = nitro_power
		nitro_particles.emitting = true
		
		# Create nitro boost effect
		create_nitro_effect()

func deactivate_nitro():
	is_nitro_active = false
	speed_multiplier = 1.0
	nitro_particles.emitting = false

func update_nitro_effect():
	if is_nitro_active:
		nitro_amount -= 50 * get_physics_process_delta_time()
		nitro_amount = max(0, nitro_amount)
		
		if nitro_amount <= 0:
			deactivate_nitro()

func check_grounded():
	is_grounded = is_on_floor()
	
	# Check for landing from jump
	if is_grounded and velocity.y > 0:
		# Perfect landing bonus
		if abs(velocity.y) < 200:
			stunt_performed.emit("perfect_landing")

func collect_coin(value: int):
	var final_value = int(value * coin_multiplier)
	coin_collected.emit(final_value)
	
	# Create coin collection effect
	create_coin_effect()

func _on_coin_entered_magnet_range(body):
	if body.is_in_group("coins"):
		# Attract coin to player
		var direction = global_position.direction_to(body.global_position)
		body.velocity = direction * 500

func create_nitro_effect():
	# Create visual nitro effect
	var nitro_effect = preload("res://scenes/effects/NitroEffect.tscn").instantiate()
	get_tree().current_scene.add_child(nitro_effect)
	nitro_effect.global_position = global_position - Vector2(0, 20)

func create_coin_effect():
	# Create coin collection effect
	var coin_effect = preload("res://scenes/effects/CoinEffect.tscn").instantiate()
	get_tree().current_scene.add_child(coin_effect)
	coin_effect.global_position = global_position

func apply_powerup(powerup_type: String, duration: float, value: float):
	match powerup_type:
		"speed_multiplier":
			speed_multiplier = value
			await get_tree().create_timer(duration).timeout
			speed_multiplier = 1.0
		"invincibility":
			is_shielded = true
			shield_effect.visible = true
			await get_tree().create_timer(duration).timeout
			is_shielded = false
			shield_effect.visible = false
		"coin_multiplier":
			coin_multiplier = value
			await get_tree().create_timer(duration).timeout
			coin_multiplier = 1.0
		"jump_multiplier":
			jump_multiplier = value
			await get_tree().create_timer(duration).timeout
			jump_multiplier = 1.0

func _on_area_entered(area):
	if area.is_in_group("obstacles") and not is_shielded:
		crash_occurred.emit()
		create_crash_effect()
		# Bounce back
		velocity.x = -velocity.x * 0.5
		current_speed *= 0.5

func create_crash_effect():
	# Create explosion effect
	var explosion = preload("res://scenes/effects/Explosion.tscn").instantiate()
	get_tree().current_scene.add_child(explosion)
	explosion.global_position = global_position