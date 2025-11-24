extends Area2D
class_name PowerUp

enum PowerUpType {
	NITRO_BOOST,
	SHIELD,
	MAGNET,
	DOUBLE_COINS,
	SUPER_JUMP,
	SLOW_MOTION
}

@export var powerup_type: PowerUpType
@export var duration: float
@export var value: float

@onready var sprite: Sprite2D = $Sprite2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

var collected: bool = false

func _ready():
	# Setup sprite based on type
	setup_powerup_visual()
	
	# Connect signals
	body_entered.connect(_on_body_entered)
	
	# Start animation
	animation_player.play("pulse")

func setup_powerup_visual():
	match powerup_type:
		PowerUpType.NITRO_BOOST:
			sprite.modulate = Color.RED
		PowerUpType.SHIELD:
			sprite.modulate = Color.BLUE
		PowerUpType.MAGNET:
			sprite.modulate = Color.PURPLE
		PowerUpType.DOUBLE_COINS:
			sprite.modulate = Color.YELLOW
		PowerUpType.SUPER_JUMP:
			sprite.modulate = Color.GREEN
		PowerUpType.SLOW_MOTION:
			sprite.modulate = Color.CYAN

func _on_body_entered(body):
	if body is PlayerVehicle and not collected:
		collect_powerup(body)

func collect_powerup(player: PlayerVehicle):
	collected = true
	
	# Apply powerup effect to player
	var type_string = get_powerup_string()
	player.apply_powerup(type_string, duration, value)
	
	# Show collection effect
	GameManager.add_score(25)
	
	# Play collection animation
	animation_player.play("collect")
	
	# Disable collision
	collision_shape.disabled = true
	
	# Remove after animation
	await animation_player.animation_finished
	queue_free()

func get_powerup_string() -> String:
	match powerup_type:
		PowerUpType.NITRO_BOOST:
			return "nitro"
		PowerUpType.SHIELD:
			return "shield"
		PowerUpType.MAGNET:
			return "magnet"
		PowerUpType.DOUBLE_COINS:
			return "double_coins"
		PowerUpType.SUPER_JUMP:
			return "super_jump"
		PowerUpType.SLOW_MOTION:
			return "slow_motion"
		_:
			return "nitro"