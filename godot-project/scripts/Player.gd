extends CharacterBody2D
class_name PlayerVehicle

@export var vehicle_data: VehicleResource
@export var max_speed: float = 400.0
@export var acceleration: float = 200.0
@export var nitro_power: float = 1.5
@export var jump_power: float = 500.0
@export var rotation_speed: float = 2.0

var current_speed: float = 0.0
var nitro_active: bool = false
var nitro_duration: float = 0.0
var shield_active: bool = false
var shield_duration: float = 0.0
var coins_collected: int = 0
var distance_traveled: float = 0.0
var is_grounded: bool = false
var rotation_angle: float = 0.0
var stunt_multiplier: float = 1.0
var air_time: float = 0.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var nitro_particles: GPUParticles2D = $NitroParticles
@onready var shield_effect: Sprite2D = $ShieldEffect
@onready var wheels: Node2D = $Wheels

func _ready():
	if vehicle_data:
		sprite.texture = vehicle_data.vehicle_texture
		max_speed = vehicle_data.speed * 50
		acceleration = vehicle_data.acceleration * 150
		nitro_power = vehicle_data.nitro_power
	
	nitro_particles.emitting = false
	shield_effect.visible = false

func _physics_process(delta):
	# Update distance
	distance_traveled += abs(velocity.x) * delta
	
	# Check if grounded
	is_grounded = is_on_floor()
	
	# Handle air time for stunts
	if not is_grounded:
		air_time += delta
		# Rotation in air based on velocity
		rotation_angle += velocity.x * delta * 0.01
	else:
		# Landing bonus for good air time
		if air_time > 0.5:
			perform_stunt_bonus()
		air_time = 0.0
		rotation_angle = 0.0
	
	# Apply gravity
	if not is_grounded:
		velocity.y += get_gravity() * delta
	
	# Handle input
	handle_input(delta)
	
	# Update power-ups
	update_powerups(delta)
	
	# Move and slide
	move_and_slide()
	
	# Update visual effects
	update_visuals()

func handle_input(delta):
	# Horizontal movement
	var direction = 0
	if Input.is_action_pressed("ui_right"):
		direction = 1
	elif Input.is_action_pressed("ui_left"):
		direction = -1
	
	# Apply acceleration
	if direction != 0:
		current_speed += direction * acceleration * delta
		current_speed = clamp(current_speed, -max_speed, max_speed)
	else:
		# Natural deceleration
		current_speed = move_toward(current_speed, 0, acceleration * delta * 0.5)
	
	velocity.x = current_speed
	
	# Jump
	if Input.is_action_just_pressed("ui_accept") and is_grounded:
		velocity.y = -jump_power
		air_time = 0.0
	
	# Nitro boost
	if Input.is_action_pressed("nitro") and nitro_duration > 0:
		activate_nitro()

func activate_nitro():
	if not nitro_active and nitro_duration > 0:
		nitro_active = true
		current_speed *= nitro_power
		nitro_particles.emitting = true

func update_powerups(delta):
	# Update nitro
	if nitro_active:
		nitro_duration -= delta
		if nitro_duration <= 0:
			nitro_active = false
			nitro_particles.emitting = false
			current_speed /= nitro_power
	
	# Update shield
	if shield_active:
		shield_duration -= delta
		if shield_duration <= 0:
			shield_active = false
			shield_effect.visible = false

func update_visuals():
	# Rotate sprite based on air rotation
	sprite.rotation = rotation_angle
	
	# Update wheels rotation
	if wheels:
		for wheel in wheels.get_children():
			if wheel is Sprite2D:
				wheel.rotation += current_speed * 0.02

func perform_stunt_bonus():
	var bonus = int(air_time * 50 * stunt_multiplier)
	GameManager.add_score(bonus)
	GameManager.show_stunt_text(bonus, global_position)

func collect_coin():
	coins_collected += 1
	GameManager.add_coins(1)
	GameManager.add_score(10)

func take_damage():
	if not shield_active:
		# Crash effect
		GameManager.crash_vehicle()
		current_speed *= 0.5
	else:
		# Shield protects
		shield_active = false
		shield_duration = 0
		shield_effect.visible = false

func apply_powerup(powerup_type: String, duration: float, value: float):
	match powerup_type:
		"nitro":
			nitro_duration = duration
		"shield":
			shield_active = true
			shield_duration = duration
			shield_effect.visible = true
		"magnet":
			# Activate coin magnet
			pass
		"double_coins":
			stunt_multiplier = value
		"super_jump":
			jump_power *= value
		"slow_motion":
			# Slow time effect
			pass