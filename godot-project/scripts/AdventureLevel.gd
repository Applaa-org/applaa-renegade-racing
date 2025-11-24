extends LevelManager
class_name AdventureLevel

@export var adventure_events: Array[String] = ["coin_rain", "nitro_storm", "shield_blessing"]
@export var special_obstacles: Array[PackedScene] = []
@export var hidden_areas: Array[Area2D] = []

var current_event: String = ""
var event_timer: float = 0.0
var event_duration: float = 0.0
var adventure_manager: AdventureManager

func _ready():
	super._ready()
	
	# Get adventure manager
	adventure_manager = GameManager.get_node("AdventureManager")
	
	# Setup adventure features
	setup_adventure_features()
	
	# Connect to adventure events
	adventure_manager.adventure_event_started.connect(_on_adventure_event_started)
	adventure_manager.adventure_event_completed.connect(_on_adventure_event_completed)

func setup_adventure_features():
	# Add special obstacles
	spawn_special_obstacles()
	
	# Create hidden areas
	create_hidden_areas()
	
	# Setup random events
	setup_random_events()

func spawn_special_obstacles():
	for obstacle_scene in special_obstacles:
		var obstacle = obstacle_scene.instantiate()
		obstacle.position = Vector2(
			randf() * track_length,
			randf_range(100, 400)
		)
		obstacle_spawner.add_child(obstacle)

func create_hidden_areas():
	# Create secret areas with bonus coins
	for i in range(3):
		var hidden_area = Area2D.new()
		var collision_shape = CollisionShape2D.new()
		var shape = RectangleShape2D.new()
		shape.size = Vector2(200, 150)
		collision_shape.shape = shape
		hidden_area.add_child(collision_shape)
		
		hidden_area.position = Vector2(
			randf() * track_length,
			randf_range(50, 200)
		)
		
		hidden_area.body_entered.connect(_on_hidden_area_entered)
		add_child(hidden_area)
		hidden_areas.append(hidden_area)

func setup_random_events():
	# Start random events during gameplay
	var event_timer = Timer.new()
	event_timer.wait_time = randf_range(10, 20)
	event_timer.timeout.connect(_trigger_random_event)
	add_child(event_timer)
	event_timer.start()

func _trigger_random_event():
	if adventure_events.size() > 0:
		var random_event = adventure_events[randi() % adventure_events.size()]
		adventure_manager.start_adventure_event(random_event)

func _on_adventure_event_started(event_data: Dictionary):
	current_event = event_data.type
	event_duration = event_data.duration
	event_timer = event_duration
	
	# Apply event effects
	apply_event_effects(event_data)

func apply_event_effects(event_data: Dictionary):
	match event_data.type:
		"coin_rain":
			spawn_coin_rain()
		"nitro_storm":
			apply_nitro_storm()
		"shield_blessing":
			apply_shield_blessing()
		"speed_demon":
			apply_speed_demon()

func spawn_coin_rain():
	# Spawn extra coins
	for i in range(20):
		var coin = preload("res://scenes/Coin.tscn").instantiate()
		coin.position = Vector2(
			randf() * track_length,
			randf_range(50, 300)
		)
		coin_spawner.add_child(coin)

func apply_nitro_storm():
	# Give player unlimited nitro
	if GameManager.player_vehicle:
		GameManager.player_vehicle.nitro_duration = 999

func apply_shield_blessing():
	# Give player automatic shield
	if GameManager.player_vehicle:
		GameManager.player_vehicle.shield_active = true
		GameManager.player_vehicle.shield_duration = 999

func apply_speed_demon():
	# Double player speed
	if GameManager.player_vehicle:
		GameManager.player_vehicle.max_speed *= 2

func _on_adventure_event_completed(event_data: Dictionary):
	# Remove event effects
	remove_event_effects(event_data)
	current_event = ""

func remove_event_effects(event_data: Dictionary):
	match event_data.type:
		"nitro_storm":
			if GameManager.player_vehicle:
				GameManager.player_vehicle.nitro_duration = 3.0
		"shield_blessing":
			if GameManager.player_vehicle:
				GameManager.player_vehicle.shield_active = false
		"speed_demon":
			if GameManager.player_vehicle:
				GameManager.player_vehicle.max_speed /= 2

func _on_hidden_area_entered(body):
	if body is PlayerVehicle:
		# Found secret area!
		GameManager.add_score(100)
		GameManager.add_coins(10)
		
		# Show discovery effect
		UIManager.show_secret_area_found()
		
		# Remove the hidden area
		var area = body as Area2D
		area.queue_free()

func _process(delta):
	# Update event timer
	if event_timer > 0:
		event_timer -= delta
		if event_timer <= 0:
			adventure_manager.complete_adventure_event()