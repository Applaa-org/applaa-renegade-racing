extends Node2D
class_name LevelManager

@export var current_level_index: int = 0
@export var parallax_background: ParallaxBackground
@export var ground_tiles: TileMap
@export var obstacle_spawner: Node
@export var coin_spawner: Node
@export var powerup_spawner: Node
@export var finish_line: Marker2D

var levels: Array[TrackResource] = []
var current_level: TrackResource
var track_length: float
var camera: Camera2D
var player_spawn_point: Marker2D
var level_complete: bool = false
var adventure_mode: bool = true
var stars_earned: int = 0
var level_stars: Dictionary = {}

signal level_completed(stars: int)
signal adventure_progress_updated(progress: float)

func _ready():
	load_all_levels()
	setup_current_level()

func load_all_levels():
	# Load all track resources from game_spec.json
	var game_spec = load("res://game_spec.json")
	
	# Create track resources for each level
	for i in range(5):
		var track = TrackResource.new()
		match i:
			0:
				track.name = "Mountain Madness"
				track.background = "mountains"
				track.difficulty = "easy"
				track.length = 2000
				track.coins = 50
				track.obstacles = ["crates", "barrels"]
				track.required_level = 1
			1:
				track.name = "Desert Dash"
				track.background = "desert"
				track.difficulty = "medium"
				track.length = 2500
				track.coins = 75
				track.obstacles = ["crates", "spikes", "barrels"]
				track.required_level = 2
			2:
				track.name = "Forest Fury"
				track.background = "forest"
				track.difficulty = "medium"
				track.length = 2300
				track.coins = 65
				track.obstacles = ["crates", "rolling_barrels"]
				track.required_level = 3
			3:
				track.name = "Snow Storm"
				track.background = "snow"
				track.difficulty = "hard"
				track.length = 2800
				track.coins = 90
				track.obstacles = ["crates", "spikes", "ice_blocks"]
				track.required_level = 4
			4:
				track.name = "City Rush"
				track.background = "city"
				track.difficulty = "hard"
				track.length = 3000
				track.coins = 100
				track.obstacles = ["crates", "barrels", "construction"]
				track.required_level = 5
		
		# Unlock first level by default
		track.unlocked = (i == 0)
		levels.append(track)

func setup_current_level():
	if current_level_index >= levels.size():
		return
	
	current_level = levels[current_level_index]
	track_length = current_level.length
	level_complete = false
	stars_earned = 0
	
	# Setup background based on track theme
	setup_background()
	
	# Generate track with adventure elements
	generate_adventure_track()
	
	# Spawn enhanced objects
	spawn_adventure_objects()
	
	# Create finish line
	create_finish_line()

func setup_background():
	# Clear existing background layers
	for child in parallax_background.get_children():
		child.queue_free()
	
	match current_level.background:
		"mountains":
			setup_mountain_background()
		"desert":
			setup_desert_background()
		"forest":
			setup_forest_background()
		"snow":
			setup_snow_background()
		"city":
			setup_city_background()

func setup_mountain_background():
	# Create multi-layer mountain parallax
	var layers = [
		{"scale": Vector2(0.1, 0.1), "texture": "mountains_far", "y_offset": 100},
		{"scale": Vector2(0.3, 0.3), "texture": "mountains_mid", "y_offset": 150},
		{"scale": Vector2(0.5, 0.5), "texture": "mountains_near", "y_offset": 200}
	]
	
	for layer_data in layers:
		var layer = ParallaxLayer.new()
		layer.motion_scale = layer_data.scale
		var bg = Sprite2D.new()
		bg.texture = preload("res://assets/backgrounds/" + layer_data.texture + ".png")
		bg.position.y = layer_data.y_offset
		layer.add_child(bg)
		parallax_background.add_child(layer)

func setup_desert_background():
	# Desert with dunes and cacti
	var layer1 = ParallaxLayer.new()
	layer1.motion_scale = Vector2(0.2, 0.2)
	var bg1 = Sprite2D.new()
	bg1.texture = preload("res://assets/backgrounds/desert_dunes.png")
	layer1.add_child(bg1)
	parallax_background.add_child(layer1)
	
	# Add cacti as foreground elements
	var layer2 = ParallaxLayer.new()
	layer2.motion_scale = Vector2(0.8, 0.8)
	for i in range(10):
		var cactus = Sprite2D.new()
		cactus.texture = preload("res://assets/props/cactus.png")
		cactus.position = Vector2(i * 300 + randf() * 100, 400)
		layer2.add_child(cactus)
	parallax_background.add_child(layer2)

func setup_forest_background():
	# Forest with trees and fog
	var layer1 = ParallaxLayer.new()
	layer1.motion_scale = Vector2(0.3, 0.3)
	var bg1 = Sprite2D.new()
	bg1.texture = preload("res://assets/backgrounds/forest_trees.png")
	layer1.add_child(bg1)
	parallax_background.add_child(layer1)
	
	# Add fog effect
	var fog_layer = ParallaxLayer.new()
	fog_layer.motion_scale = Vector2(0.1, 0.1)
	var fog = Sprite2D.new()
	fog.texture = preload("res://assets/effects/fog.png")
	fog.modulate = Color(1, 1, 1, 0.3)
	fog_layer.add_child(fog)
	parallax_background.add_child(fog_layer)

func setup_snow_background():
	# Snow mountains with falling snow
	var layer1 = ParallaxLayer.new()
	layer1.motion_scale = Vector2(0.2, 0.2)
	var bg1 = Sprite2D.new()
	bg1.texture = preload("res://assets/backgrounds/snow_mountains.png")
	layer1.add_child(bg1)
	parallax_background.add_child(layer1)
	
	# Add snow particles
	var snow_particles = GPUParticles2D.new()
	snow_particles.position = Vector2(0, 0)
	snow_particles.amount = 100
	snow_particles.lifetime = 10.0
	snow_particles.process_material = create_snow_material()
	add_child(snow_particles)

func setup_city_background():
	# City skyline with buildings
	var layer1 = ParallaxLayer.new()
	layer1.motion_scale = Vector2(0.1, 0.1)
	var bg1 = Sprite2D.new()
	bg1.texture = preload("res://assets/backgrounds/city_skyline.png")
	layer1.add_child(bg1)
	parallax_background.add_child(layer1)
	
	# Add buildings at different depths
	var layer2 = ParallaxLayer.new()
	layer2.motion_scale = Vector2(0.4, 0.4)
	for i in range(15):
		var building = Sprite2D.new()
		building.texture = preload("res://assets/props/building_" + str(i % 3 + 1) + ".png")
		building.position = Vector2(i * 200, 300)
		layer2.add_child(building)
	parallax_background.add_child(layer2)

func generate_adventure_track():
	# Clear existing tiles
	ground_tiles.clear()
	
	# Generate varied terrain with adventure elements
	var tile_set = preload("res://assets/tiles/ground_tiles.tres")
	ground_tiles.tile_set = tile_set
	
	# Create terrain based on level theme
	for x in range(0, int(track_length / 64)):
		var base_height = 8
		var height_variation = 0
		
		match current_level.background:
			"mountains":
				height_variation = sin(x * 0.05) * 4 + sin(x * 0.1) * 2
			"desert":
				height_variation = sin(x * 0.03) * 2
			"forest":
				height_variation = sin(x * 0.04) * 3 + cos(x * 0.08) * 1
			"snow":
				height_variation = sin(x * 0.06) * 5
			"city":
				height_variation = sin(x * 0.02) * 1
		
		var height = base_height + height_variation
		
		# Add ground tiles
		for y in range(height, 12):
			ground_tiles.set_cell(0, Vector2i(x, y), 0, Vector2i(0, 0))
		
		# Add adventure features
		if x % 30 == 20:
			# Create ramp
			for ramp_x in range(4):
				for ramp_y in range(height - ramp_x, height + 2):
					ground_tiles.set_cell(0, Vector2i(x + ramp_x, ramp_y), 0, Vector2i(1, 0))
		
		elif x % 40 == 30:
			# Create jump platform
			for platform_x in range(3):
				for platform_y in range(height - 3, height):
					ground_tiles.set_cell(0, Vector2i(x + platform_x, platform_y), 0, Vector2i(2, 0))
		
		elif x % 50 == 40 and current_level.difficulty != "easy":
			# Create loop (for advanced levels)
			if current_level.background == "city" or current_level.background == "mountains":
				create_loop_section(x, height)

func create_loop_section(start_x: int, base_height: int):
	# Create a loop section for advanced tracks
	var loop_height = 6
	var loop_width = 8
	
	# Loop entrance ramp
	for i in range(3):
		for j in range(base_height - i, base_height + loop_height):
			ground_tiles.set_cell(0, Vector2i(start_x + i, j), 0, Vector2i(1, 0))
	
	# Loop top
	for i in range(loop_width):
		ground_tiles.set_cell(0, Vector2i(start_x + 3 + i, base_height + loop_height), 0, Vector2i(0, 0))
	
	# Loop exit ramp
	for i in range(3):
		for j in range(base_height + loop_height - i, base_height + loop_height + 2):
			ground_tiles.set_cell(0, Vector2i(start_x + 3 + loop_width + i, j), 0, Vector2i(1, 0))

func spawn_adventure_objects():
	# Clear existing objects
	for child in obstacle_spawner.get_children():
		child.queue_free()
	for child in coin_spawner.get_children():
		child.queue_free()
	for child in powerup_spawner.get_children():
		child.queue_free()
	
	# Spawn coins with adventure patterns
	spawn_coin_patterns()
	
	# Spawn obstacles based on difficulty
	spawn_adventure_obstacles()
	
	# Spawn power-ups strategically
	spawn_strategic_powerups()
	
	# Add adventure-specific elements
	if adventure_mode:
		spawn_adventure_elements()

func spawn_coin_patterns():
	# Create coin patterns for more engaging collection
	var patterns = ["line", "arc", "zigzag", "circle"]
	
	for i in range(current_level.coins):
		var pattern = patterns[i % patterns.size()]
		var coin_group = []
		
		match pattern:
			"line":
				for j in range(5):
					var coin = preload("res://scenes/Coin.tscn").instantiate()
					coin.position = Vector2(
						randf() * track_length,
						randf_range(200, 400) + j * 30
					)
					coin_spawner.add_child(coin)
			"arc":
				for j in range(7):
					var angle = (PI * j) / 6
					var coin = preload("res://scenes/Coin.tscn").instantiate()
					coin.position = Vector2(
						randf() * track_length,
						300 + sin(angle) * 50
					)
					coin_spawner.add_child(coin)
			"zigzag":
				for j in range(6):
					var coin = preload("res://scenes/Coin.tscn").instantiate()
					coin.position = Vector2(
						randf() * track_length + j * 50,
						300 + (j % 2) * 60
					)
					coin_spawner.add_child(coin)
			"circle":
				for j in range(8):
					var angle = (PI * 2 * j) / 8
					var coin = preload("res://scenes/Coin.tscn").instantiate()
					coin.position = Vector2(
						randf() * track_length + cos(angle) * 40,
						300 + sin(angle) * 40
					)
					coin_spawner.add_child(coin)

func spawn_adventure_obstacles():
	var obstacle_count = current_level.obstacles.size() * 8
	
	for i in range(obstacle_count):
		var obstacle_type = current_level.obstacles[randi() % current_level.obstacles.size()]
		var obstacle = spawn_obstacle(obstacle_type)
		
		# Strategic placement
		var x = randf() * track_length
		var y = randf_range(150, 450)
		
		# Place obstacles in challenging positions
		if current_level.difficulty == "hard":
			# Place on ramps and jumps
			if i % 3 == 0:
				y = randf_range(100, 250)
		
		obstacle.position = Vector2(x, y)
		obstacle_spawner.add_child(obstacle)

func spawn_strategic_powerups():
	# Place power-ups at strategic locations
	var powerup_types = ["nitro", "shield", "magnet", "double", "jump"]
	var powerup_count = 15
	
	for i in range(powerup_count):
		var powerup = preload("res://scenes/PowerUp.tscn").instantiate()
		var powerup_script = powerup.get_node(".")
		powerup_script.powerup_type = powerup_types[i % powerup_types.size()]
		powerup_script.duration = 3.0 + randf() * 2.0
		powerup_script.value = 1.5 + randf() * 0.5
		
		# Strategic placement - before difficult sections
		var x = (track_length / powerup_count) * i + randf() * 100
		var y = randf_range(200, 400)
		
		powerup.position = Vector2(x, y)
		powerup_spawner.add_child(powerup)

func spawn_adventure_elements():
	# Add special adventure elements based on level theme
	match current_level.background:
		"mountains":
			spawn_mountain_elements()
		"desert":
			spawn_desert_elements()
		"forest":
			spawn_forest_elements()
		"snow":
			spawn_snow_elements()
		"city":
			spawn_city_elements()

func spawn_mountain_elements():
	# Add falling rocks and eagles
	for i in range(5):
		var rock = preload("res://scenes/obstacles/FallingRock.tscn").instantiate()
		rock.position = Vector2(randf() * track_length, 100)
		obstacle_spawner.add_child(rock)

func spawn_desert_elements():
	# Add sandstorms and mirages
	for i in range(3):
		var sandstorm = preload("res://scenes/effects/Sandstorm.tscn").instantiate()
		sandstorm.position = Vector2(randf() * track_length, 200)
		add_child(sandstorm)

func spawn_forest_elements():
	# Add falling leaves and animals
	for i in range(8):
		var leaf = preload("res://scenes/effects/FallingLeaf.tscn").instantiate()
		leaf.position = Vector2(randf() * track_length, randf_range(50, 150))
		add_child(leaf)

func spawn_snow_elements():
	# Add avalanches and ice patches
	for i in range(4):
		var avalanche = preload("res://scenes/obstacles/Avalanche.tscn").instantiate()
		avalanche.position = Vector2(randf() * track_length, 100)
		obstacle_spawner.add_child(avalanche)

func spawn_city_elements():
	# Add traffic and construction
	for i in range(6):
		var traffic = preload("res://scenes/obstacles/Traffic.tscn").instantiate()
		traffic.position = Vector2(randf() * track_length, 300)
		obstacle_spawner.add_child(traffic)

func create_finish_line():
	# Create finish line with celebration effects
	finish_line.position = Vector2(track_length - 100, 300)
	
	# Add finish line banner
	var banner = Sprite2D.new()
	banner.texture = preload("res://assets/ui/finish_banner.png")
	banner.position = Vector2(0, -50)
	finish_line.add_child(banner)
	
	# Add celebration particles
	var celebration_particles = GPUParticles2D.new()
	celebration_particles.position = Vector2(0, 0)
	celebration_particles.amount = 50
	celebration_particles.lifetime = 3.0
	celebration_particles.process_material = create_celebration_material()
	finish_line.add_child(celebration_particles)

func check_level_completion(player_position: float):
	if not level_complete and player_position >= track_length - 200:
		level_complete = true
		calculate_stars()
		level_completed.emit(stars_earned)
		unlock_next_level()

func calculate_stars():
	# Calculate stars based on performance
	var player = get_tree().get_first_node_in_group("player")
	if not player:
		return
	
	var score = GameManager.current_score
	var coins = GameManager.total_coins
	var time = Time.get_time_dict_from_system()
	
	# Star criteria
	var score_threshold = current_level.coins * 20
	var coin_threshold = current_level.coins * 0.8
	
	stars_earned = 1  # Always get at least 1 star for completing
	
	if score >= score_threshold:
		stars_earned += 1
	
	if coins >= coin_threshold:
		stars_earned += 1
	
	# Bonus star for perfect run (no crashes)
	if player.get("crash_count") == 0:
		stars_earned = min(stars_earned + 1, 3)
	
	# Save stars for this level
	level_stars[current_level.name] = stars_earned

func unlock_next_level():
	# Unlock next level if enough stars earned
	if stars_earned >= 2 and current_level_index + 1 < levels.size():
		levels[current_level_index + 1].unlocked = true
		GameManager.save_game_data()

func get_level_progress() -> float:
	var player = get_tree().get_first_node_in_group("player")
	if not player:
		return 0.0
	
	return min(player.position.x / track_length, 1.0)

func get_total_adventure_progress() -> float:
	var unlocked_levels = 0
	for level in levels:
		if level.unlocked:
			unlocked_levels += 1
	
	return float(unlocked_levels) / float(levels.size())

# Helper functions for particle materials
func create_snow_material() -> ParticleProcessMaterial:
	var material = ParticleProcessMaterial.new()
	material.direction = Vector3(0, 1, 0)
	material.initial_velocity_min = 20.0
	material.initial_velocity_max = 40.0
	material.angular_velocity_min = -1.0
	material.angular_velocity_max = 1.0
	return material

func create_celebration_material() -> ParticleProcessMaterial:
	var material = ParticleProcessMaterial.new()
	material.direction = Vector3(0, -1, 0)
	material.spread = 45.0
	material.initial_velocity_min = 50.0
	material.initial_velocity_max = 100.0
	material.angular_velocity_min = -5.0
	material.angular_velocity_max = 5.0
	return material