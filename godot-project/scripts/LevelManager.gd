extends Node

@export var level_scenes: Array[PackedScene] = []
@export var level_data: Array[Dictionary] = []

func _ready():
	# Load level data from resources
	load_level_data()

func load_level_data():
	# Load level configurations
	var level_config = preload("res://data/levels/LevelConfig.tres")
	if level_config:
		level_data = level_config.levels

func get_level_count() -> int:
	return level_data.size()

func load_level(level_index: int) -> Dictionary:
	if level_index < 0 or level_index >= level_data.size():
		return {}
	
	return level_data[level_index]

func generate_track(level_data: Dictionary) -> Node2D:
	var track = Node2D.new()
	track.name = "Track"
	
	# Generate track based on level data
	generate_terrain(track, level_data)
	generate_obstacles(track, level_data)
	generate_coins(track, level_data)
	generate_powerups(track, level_data)
	generate_decorations(track, level_data)
	
	return track

func generate_terrain(track: Node2D, level_data: Dictionary):
	var terrain_type = level_data.get("background", "mountains")
	
	match terrain_type:
		"mountains":
			generate_mountain_terrain(track)
		"desert":
			generate_desert_terrain(track)
		"forest":
			generate_forest_terrain(track)
		"snow":
			generate_snow_terrain(track)
		"city":
			generate_city_terrain(track)

func generate_mountain_terrain(track: Node2D):
	# Create mountain terrain with hills and

# ... continuing from above

func generate_mountain_terrain(track: Node2D):
	# Create mountain terrain with hills and ramps
	var terrain = Node2D.new()
	terrain.name = "MountainTerrain"
	
	# Generate ground segments
	for i in range(20):
		var ground_segment = StaticBody2D.new()
		ground_segment.name = "GroundSegment_%d" % i
		
		var collision_shape = CollisionShape2D.new()
		var rectangle_shape = RectangleShape2D.new()
		rectangle_shape.size = Vector2(200, 50)
		collision_shape.shape = rectangle_shape
		
		# Vary height for hills
		var height_variation = sin(i * 0.5) * 100
		ground_segment.position = Vector2(i * 200, 550 + height_variation)
		
		ground_segment.add_child(collision_shape)
		terrain.add_child(ground_segment)
		
		# Add visual sprite
		var sprite = Sprite2D.new()
		sprite.texture = load("res://assets/textures/terrain/grass.png")
		sprite.position = Vector2(0, -25)
		ground_segment.add_child(sprite)
	
	# Generate ramps
	for i in range(5):
		var ramp = StaticBody2D.new()
		ramp.name = "Ramp_%d" % i
		
		var collision_shape = CollisionShape2D.new()
		var ramp_shape = RectangleShape2D.new()
		ramp_shape.size = Vector2(100, 20)
		collision_shape.shape = ramp_shape
		collision_shape.rotation = deg_to_rad(-30)
		
		ramp.position = Vector2(300 + i * 400, 450)
		ramp.add_child(collision_shape)
		terrain.add_child(ramp)
		
		# Add visual
		var sprite = Sprite2D.new()
		sprite.texture = load("res://assets/textures/terrain/ramp.png")
		sprite.position = Vector2(0, -10)
		ramp.add_child(sprite)
	
	track.add_child(terrain)

func generate_desert_terrain(track: Node2D):
	# Create desert terrain with dunes
	var terrain = Node2D.new()
	terrain.name = "DesertTerrain"
	
	# Generate sand dunes
	for i in range(15):
		var dune = StaticBody2D.new()
		dune.name = "Dune_%d" % i
		
		var collision_shape = CollisionShape2D.new()
		var dune_shape = RectangleShape2D.new()
		dune_shape.size = Vector2(300, 80)
		collision_shape.shape = dune_shape
		
		var height_variation = sin(i * 0.3) * 150
		dune.position = Vector2(i * 250, 520 + height_variation)
		
		dune.add_child(collision_shape)
		terrain.add_child(dune)
		
		# Add sand texture
		var sprite = Sprite2D.new()
		sprite.texture = load("res://assets/textures/terrain/sand.png")
		sprite.position = Vector2(0, -40)
		dune.add_child(sprite)
	
	track.add_child(terrain)

func generate_forest_terrain(track: Node2D):
	# Create forest terrain with trees and logs
	var terrain = Node2D.new()
	terrain.name = "ForestTerrain"
	
	# Generate forest floor
	for i in range(25):
		var ground = StaticBody2D.new()
		ground.name = "ForestGround_%d" % i
		
		var collision_shape = CollisionShape2D.new()
		var ground_shape = RectangleShape2D.new()
		ground_shape.size = Vector2(150, 40)
		collision_shape.shape = ground_shape
		
		var height_variation = sin(i * 0.4) * 80
		ground.position = Vector2(i * 150, 540 + height_variation)
		
		ground.add_child(collision_shape)
		terrain.add_child(ground)
		
		# Add dirt texture
		var sprite = Sprite2D.new()
		sprite.texture = load("res://assets/textures/terrain/dirt.png")
		sprite.position = Vector2(0, -20)
		ground.add_child(sprite)
	
	track.add_child(terrain)

func generate_snow_terrain(track: Node2D):
	# Create snow terrain with ice patches
	var terrain = Node2D.new()
	terrain.name = "SnowTerrain"
	
	# Generate snow ground
	for i in range(20):
		var snow_ground = StaticBody2D.new()
		snow_ground.name = "SnowGround_%d" % i
		
		var collision_shape = CollisionShape2D.new()
		var snow_shape = RectangleShape2D.new()
		snow_shape.size = Vector2(180, 45)
		collision_shape.shape = snow_shape
		
		var height_variation = sin(i * 0.6) * 60
		snow_ground.position = Vector2(i * 180, 530 + height_variation)
		
		snow_ground.add_child(collision_shape)
		terrain.add_child(snow_ground)
		
		# Add snow texture
		var sprite = Sprite2D.new()
		sprite.texture = load("res://assets/textures/terrain/snow.png")
		sprite.position = Vector2(0, -22)
		snow_ground.add_child(sprite)
	
	track.add_child(terrain)

func generate_city_terrain(track: Node2D):
	# Create city terrain with buildings and roads
	var terrain = Node2D.new()
	terrain.name = "CityTerrain"
	
	# Generate road segments
	for i in range(30):
		var road = StaticBody2D.new()
		road.name = "Road_%d" % i
		
		var collision_shape = CollisionShape2D.new()
		var road_shape = RectangleShape2D.new()
		road_shape.size = Vector2(120, 35)
		collision_shape.shape = road_shape
		
		road.position = Vector2(i * 120, 535)
		
		road.add_child(collision_shape)
		terrain.add_child(road)
		
		# Add asphalt texture
		var sprite = Sprite2D.new()
		sprite.texture = load("res://assets/textures/terrain/asphalt.png")
		sprite.position = Vector2(0, -17)
		road.add_child(sprite)
	
	track.add_child(terrain)

func generate_obstacles(track: Node2D, level_data: Dictionary):
	var obstacles_node = Node2D.new()
	obstacles_node.name = "Obstacles"
	
	var obstacle_types = level_data.get("obstacles", ["crates"])
	var obstacle_count = level_data.get("obstacle_count", 10)
	
	for i in range(obstacle_count):
		var obstacle_type = obstacle_types[randi() % obstacle_types.size()]
		var obstacle = create_obstacle(obstacle_type)
		obstacle.position = Vector2(
			randf_range(100, 700),
			randf_range(100, 400)
		)
		obstacles_node.add_child(obstacle)
	
	track.add_child(obstacles_node)

func create_obstacle(obstacle_type: String) -> StaticBody2D:
	var obstacle = StaticBody2D.new()
	obstacle.name = "Obstacle"
	
	var collision_shape = CollisionShape2D.new()
	var shape: Shape2D
	
	match obstacle_type:
		"crates":
			shape = RectangleShape2D.new()
			shape.size = Vector2(40, 40)
			obstacle.name = "Crate"
		"barrels":
			shape = CircleShape2D.new()
			shape.radius = 25
			obstacle.name = "Barrel"
		"spikes":
			shape = ConvexPolygonShape2D.new()
			# Create triangle shape for spikes
			var points = PackedVector2Array([
				Vector2(-20, 20),
				Vector2(0, -20),
				Vector2(20, 20)
			])
			shape.points = points
			obstacle.name = "Spikes"
		"rolling_barrels":
			shape = CircleShape2D.new()
			shape.radius = 30
			obstacle.name = "RollingBarrel"
		"ice_blocks":
			shape = RectangleShape2D.new()
			shape.size = Vector2(50, 50)
			obstacle.name = "IceBlock"
		"construction":
			shape = RectangleShape2D.new()
			shape.size = Vector2(60, 80)
			obstacle.name = "Construction"
		_:
			shape = RectangleShape2D.new()
			shape.size = Vector2(40, 40)
	
	collision_shape.shape = shape
	obstacle.add_child(collision_shape)
	
	# Add obstacle to group for collision detection
	obstacle.add_to_group("obstacles")
	
	# Add visual sprite
	var sprite = Sprite2D.new()
	var texture_path = "res://assets/textures/obstacles/%s.png" % obstacle_type.to_lower()
	if ResourceLoader.exists(texture_path):
		sprite.texture = load(texture_path)
	else:
		# Create colored rectangle as fallback
		
	# Create colored rectangle as fallback
		sprite.modulate = Color.RED
		var rect_texture = ImageTexture.new()
		var image = Image.create(40, 40, false, Image.FORMAT_RGB8)
		image.fill(Color.RED)
		rect_texture.set_image(image)
		sprite.texture = rect_texture
	
	sprite.position = Vector2(0, 0)
	obstacle.add_child(sprite)
	
	return obstacle

func generate_coins(track: Node2D, level_data: Dictionary):
	var coins_node = Node2D.new()
	coins_node.name = "Coins"
	
	var coin_count = level_data.get("coins", 50)
	
	for i in range(coin_count):
		var coin = create_coin()
		coin.position = Vector2(
			randf_range(50, 750),
			randf_range(50, 450)
		)
		coins_node.add_child(coin)
	
	track.add_child(coins_node)

func create_coin() -> Area2D:
	var coin = Area2D.new()
	coin.name = "Coin"
	
	var collision_shape = CollisionShape2D.new()
	var circle_shape = CircleShape2D.new()
	circle_shape.radius = 15
	collision_shape.shape = circle_shape
	coin.add_child(collision_shape)
	
	# Add to coins group
	coin.add_to_group("coins")
	
	# Add visual sprite
	var sprite = Sprite2D.new()
	var coin_texture = preload("res://assets/textures/items/coin.png")
	if coin_texture:
		sprite.texture = coin_texture
	else:
		# Create golden circle as fallback
		sprite.modulate = Color.GOLD
		var circle_texture = ImageTexture.new()
		var image = Image.create(30, 30, false, Image.FORMAT_RGB8)
		image.fill(Color.GOLD)
		circle_texture.set_image(image)
		sprite.texture = circle_texture
	
	sprite.position = Vector2(0, 0)
	coin.add_child(sprite)
	
	# Add animation
	var animation_player = AnimationPlayer.new()
	coin.add_child(animation_player)
	
	# Create rotation animation
	var animation = Animation.new()
	var track = Animation.TYPE_ROTATION
	var rotation_track = animation.add_track(Animation.TYPE_VALUE)
	animation.track_set_path(rotation_track, "rotation")
	animation.track_insert_key(rotation_track, 0.0, 0.0)
	animation.track_insert_key(rotation_track, 2.0, 360.0)
	animation.length = 2.0
	animation.loop = true
	
	animation_player.add_animation("rotate", animation)
	animation_player.play("rotate")
	
	return coin

func generate_powerups(track: Node2D, level_data: Dictionary):
	var powerups_node = Node2D.new()
	powerups_node.name = "Powerups"
	
	var powerup_types = ["nitro", "shield", "magnet", "double_coins", "super_jump", "slow_motion"]
	var powerup_count = 8
	
	for i in range(powerup_count):
		var powerup_type = powerup_types[randi() % powerup_types.size()]
		var powerup = create_powerup(powerup_type)
		powerup.position = Vector2(
			randf_range(100, 700),
			randf_range(100, 400)
		)
		powerups_node.add_child(powerup)
	
	track.add_child(powerups_node)

func create_powerup(powerup_type: String) -> Area2D:
	var powerup = Area2D.new()
	powerup.name = "Powerup_%s" % powerup_type
	
	var collision_shape = CollisionShape2D.new()
	var circle_shape = CircleShape2D.new()
	circle_shape.radius = 20
	collision_shape.shape = circle_shape
	powerup.add_child(collision_shape)
	
	# Add to powerups group
	powerup.add_to_group("powerups")
	
	# Store powerup type
	powerup.set_meta("powerup_type", powerup_type)
	
	# Add visual sprite
	var sprite = Sprite2D.new()
	var texture_path = "res://assets/textures/powerups/%s.png" % powerup_type
	if ResourceLoader.exists(texture_path):
		sprite.texture = load(texture_path)
	else:
		# Create colored circle with icon as fallback
		match powerup_type:
			"nitro":
				sprite.modulate = Color.ORANGE
			"shield":
				sprite.modulate = Color.BLUE
			"magnet":
				sprite.modulate = Color.RED
			"double_coins":
				sprite.modulate = Color.GOLD
			"super_jump":
				sprite.modulate = Color.GREEN
			"slow_motion":
				sprite.modulate = Color.PURPLE
			_:
				sprite.modulate = Color.WHITE
		
		var circle_texture = ImageTexture.new()
		var image = Image.create(40, 40, false, Image.FORMAT_RGB8)
		image.fill(sprite.modulate)
		circle_texture.set_image(image)
		sprite.texture = circle_texture
	
	sprite.position = Vector2(0, 0)
	powerup.add_child(sprite)
	
	# Add floating animation
	var animation_player = AnimationPlayer.new()
	powerup.add_child(animation_player)
	
	var animation = Animation.new()
	var position_track = animation.add_track(Animation.TYPE_VALUE)
	animation.track_set_path(position_track, "position:y")
	animation.track_insert_key(position_track, 0.0, 0.0)
	animation.track_insert_key(position_track, 1.0, -10.0)
	animation.track_insert_key(position_track, 2.0, 0.0)
	animation.length = 2.0
	animation.loop = true
	
	animation_player.add_animation("float", animation)
	animation_player.play("float")
	
	return powerup

func generate_decorations(track: Node2D, level_data: Dictionary):
	var decorations_node = Node2D.new()
	decorations_node.name = "Decorations"
	
	var background_type = level_data.get("background", "mountains")
	
	match background_type:
		"mountains":
			generate_mountain_decorations(decorations_node)
		"desert":
			generate_desert_decorations(decorations_node)
		"forest":
			generate_forest_decorations(decorations_node)
		"snow":
			generate_snow_decorations(decorations_node)
		"city":
			generate_city_decorations(decorations_node)
	
	track.add_child(decorations_node)

func generate_mountain_decorations(decorations_node: Node2D):
	# Add mountain background elements
	for i in range(10):
		var mountain = Sprite2D.new()
		mountain.texture = preload("res://assets/textures/backgrounds/mountain.png")
		mountain.position = Vector2(i * 200, 200)
		mountain.z_index = -10
		decorations_node.add_child(mountain)
	
	# Add clouds
	for i in range(8):
		var cloud = Sprite2D.new()
		cloud.texture = preload("res://assets/textures/backgrounds/cloud.png")
		cloud.position = Vector2(randf_range(0, 800), randf_range(50, 150))
		cloud.z_index = -20
		cloud.modulate = Color.WHITE
		decorations_node.add_child(cloud)

func generate_desert_decorations(decorations_node: Node2D):
	# Add cacti
	for i in range(12):
		var cactus = Sprite2D.new()
		cactus.texture = preload("res://assets/textures/backgrounds/cactus.png")
		cactus.position = Vector2(randf_range(50, 750), randf_range(300, 500))
		cactus.z_index = -5
		decorations_node.add_child(cactus)
	
	# Add desert rocks
	for i in range(8):
		var rock = Sprite2D.new()
		rock.texture = preload("res://assets/textures/backgrounds/rock.png")
		rock.position = Vector2(randf_range(100, 700), randf_range(350, 480))
		rock.z_index = -5
		decorations_node.add_child(rock)

func generate_forest_decorations(decorations_node: Node2D):
	# Add trees
	for i in range(15):
		var tree = Sprite2D.new()
		tree.texture = preload("res://assets/textures/backgrounds/tree.png")
		tree.position = Vector2(randf_range(50, 750), randf_range(250, 450))
		tree.z_index = -5
		decorations_node.add_child(tree)
	
	# Add bushes
	for i in range(10):
		var bush = Sprite2D.new()
		bush.texture = preload("res://assets/textures/backgrounds/bush.png")
		bush.position = Vector2(randf_range(100, 700), randf_range(400, 520))
		bush.z_index = -3
		decorations_node.add_child(bush)

func generate_snow_decorations(decorations_node: Node2D):
	# Add snow trees
	for i in range(12):
		var snow_tree = Sprite2D.new()
		snow_tree.texture = preload("res://assets/textures/backgrounds/snow_tree.png")
		snow_tree.position = Vector2(randf_range(50, 750), randf_range(280, 450))
		snow_tree.z_index = -5
		decorations_node.add_child(snow_tree)
	
	# Add ice formations
	for i in range(6):
		var ice = Sprite2D.new()
		ice.texture = preload("res://assets/textures/backgrounds/ice.png")
		ice.position = Vector2(randf_range(150, 650), randf_range(350, 480))
		ice.z_index = -4
		decorations_node.add_child(ice)

func generate_city_decorations(decorations_node: Node2D):
	# Add buildings
	for i in range(20):
		var building = Sprite2D.new()
		building.texture = preload("res://assets/textures/backgrounds/building.png")
		building.position = Vector2(i * 80, 300)
		building.z_index = -8
		decorations_node.add_child(building)
	
	# Add street lights
	for i in range(10):
		var street_light = Sprite2D.new()
		street_light.texture = preload("res://assets/textures/backgrounds/street_light.png")
		street_light.position = Vector2(i * 150, 480)
		street_light.z_index = -2
		decorations_node.add_child(street_light)