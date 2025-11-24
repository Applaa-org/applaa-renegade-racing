extends Area2D
class_name Coin

@onready var sprite: Sprite2D = $Sprite2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

var collected: bool = false
var magnet_active: bool = false
var magnet_target: Node2D

func _ready():
	# Connect body entered signal
	body_entered.connect(_on_body_entered)
	
	# Start idle animation
	animation_player.play("float")

func _on_body_entered(body):
	if body is PlayerVehicle and not collected:
		collect_coin(body)

func collect_coin(player: PlayerVehicle):
	collected = true
	player.collect_coin()
	
	# Play collection effect
	animation_player.play("collect")
	
	# Disable collision
	collision_shape.disabled = true
	
	# Remove after animation
	await animation_player.animation_finished
	queue_free()

func activate_magnet(target: Node2D):
	magnet_active = true
	magnet_target = target

func _physics_process(delta):
	if magnet_active and magnet_target:
		# Move towards player when magnet is active
		var direction = (magnet_target.global_position - global_position).normalized()
		global_position += direction * 500 * delta