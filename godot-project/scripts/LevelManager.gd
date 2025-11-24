extends Node2D
class_name LevelManager

@export var track_data: TrackResource
@export var parallax_background: ParallaxBackground
@export var ground_tiles: TileMap
@export var obstacle_spawner: Node
@export var coin_spawner: Node
@export var powerup_spawner: Node

var track_length: float
var camera: Camera2D
var player_spawn_point: Marker2D

func _ready():
	track_length = track_data.length
	setup_track()
	spawn_initial_objects()

func setup_track():
	# Setup parallax background based on track theme
	match track_data.background:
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
	
	# Generate track tiles
	generate_track_tiles()

func setup_mountain_background():
	# Create mountain parallax layers
	var layer1 = ParallaxLayer.new()
	layer1.motion_scale = Vector2(0.2, 0.2)
	var bg1 = Sprite2D.new()
	bg1.texture = preload("res://assets/backgrounds/mountains_far.png")
	layer1.add_child(bg1)
	parallax_background.add_child(layer1)
	
	var layer2 = ParallaxLayer.new()
	layer2.motion_scale = Vector2(0.5, 0.5)
	var bg2 = Sprite2D.new()
	bg2.texture = preload("res://assets/backgrounds/mountains_near.png")
	layer2.add_child(bg2)
	parallax_background.add_child(layer2)

func setup_desert_background():
	# Create desert parallax layers
	var layer1 = ParallaxLayer.new()
	layer1.motion_scale = Vector2(0.3, 0.3)
	var bg1 = Sprite2D.new()
	bg1.texture = preload("res://assets/backgrounds/desert_dunes.png")
	layer1.add_child(bg1)
	parallax_background.add_child(layer1)

func setup_forest_background():
	# Create forest parallax layers
	var layer1 = ParallaxLayer.new()
	layer1.motion_scale = Vector2(0.4, 0.4)
	var bg1 = Sprite2D.new()
	bg1.texture = preload("res://assets/backgrounds/forest_trees.png")
	layer1.add_child(bg1)
	parallax_background.add_child(layer1)

func setup_snow_background():
	# Create snow parallax layers
	var layer1 = ParallaxLayer.new()
	layer1.motion_scale = Vector2(0.3, 0.3)
	var bg1 = Sprite2D.new()
	bg1.texture = preload("res://assets/backgrounds/snow_mountains.png")
	layer1.add_child(bg1)
	parallax_background.add_child(layer1)

func setup_city_background():
	# Create city parallax layers
	var layer1 = ParallaxLayer.new()
	layer1.motion_scale = Vector2(0.2, 0.2)
	var bg1 = Sprite2D.new()
	bg1.texture = preload("res://assets/backgrounds/city_skyline.png")
	layer1.add_child(bg1)
	parallax_background.add_child(layer1)

func generate_track_tiles():
	# Generate ground tiles with hills and ramps
	var tile_set = preload("res://assets/tiles/ground_tiles.tres")
	ground_tiles.tile_set = tile_set
	
	# Create varied terrain
	for x in range(0, int(track_length / 64)):
		var height = 8 + sin(x * 0.1) * 3  # Wave pattern for hills
		for y in range(height, 12):
			ground_tiles.set_cell(0, Vector2i(x, y), 0, Vector2i(0, 0))
		
		# Add ramps occasionally
		if x % 20 == 15:
			for ramp_x in range(3):
				for ramp_y in range(height - ramp_x, height + 1):
					ground_tiles.set_cell(0, Vector2i(x + ramp_x, ramp_y), 0, Vector2i(1, 0))

func spawn_initial_objects():
	# Spawn coins along the track
	for i in range(track_data.coins):
		var coin = preload("res://scenes/Coin.tscn").instantiate()
		coin.position = Vector2(
			randf() * track_length,
			randf_range(200, 400)
		)
		coin_spawner.add_child(coin)
	
	# Spawn obstacles based on track difficulty
	var obstacle_count = track_data.obstacles.size() * 5
	for i in range(obstacle_count):
		var obstacle_type = track_data.obstacles[randi() % track_data.obstacles.size()]
		var obstacle = spawn_obstacle(obstacle_type)
		obstacle.position = Vector2(
			randf() * track_length,
			randf_range(150, 450)
		)
		obstacle_spawner.add_child(obstacle)

func spawn_obstacle(type: String) -> Node2D:
	match type:
		"crates":
			return preload("res://scenes/obstacles/CrateStack.tscn").instantiate()
		"barrels":
			return preload("res://scenes/obstacles/Barrel.tscn").instantiate()
		"spikes":
			return preload("res://scenes/obstacles/Spikes.tscn").instantiate()
		"rolling_barrels":
			return preload("res://scenes/obstacles/RollingBarrel.tscn").instantiate()
		"ice_blocks":
			return preload("res://scenes/obstacles/IceBlock.tscn").instantiate()
		"construction":
			return preload("res://scenes/obstacles/ConstructionCone.tscn").instantiate()
		_:
			return preload("res://scenes/obstacles/CrateStack.tscn").instantiate()