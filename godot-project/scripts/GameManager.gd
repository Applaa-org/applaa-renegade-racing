extends Node

signal score_changed(new_score: int)
signal coins_changed(new_coins: int)
signal distance_changed(new_distance: float)
signal game_over()
signal level_completed(stars: int)
signal adventure_progress_updated(progress: float)

var current_score: int = 0
var total_coins: int = 0
var current_distance: float = 0.0
var current_level: int = 0
var player_vehicle: PlayerVehicle
var game_paused: bool = false
var game_started: bool = false

var unlocked_vehicles: Array[String] = ["Fire Blazer"]
var vehicle_upgrades: Dictionary = {}
var level_stars: Dictionary = {}
var statistics: Dictionary = {}

func _ready():
	# Load saved data
	load_game_data()
	
	# Initialize statistics
	statistics = {
		"total_stunts": 0,
		"levels_completed": 0,
		"total_crashes": 0,
		"nitro_uses": 0,
		"coins_collected": 0,
		"distance_traveled": 0.0
	}

func start_level(level_index: int):
	current_level = level_index
	current_score = 0
	current_distance = 0.0
	game_started = true
	game_paused = false
	
	# Update adventure manager missions
	var adventure_manager = get_node_or_null("/root/AdventureManager")
	if adventure_manager:
		adventure_manager.update_mission_progress("complete_level", 1)
	
	get_tree().change_scene_to_file("res://scenes/Gameplay.tscn")

func complete_level_with_stars(stars: int):
	level_stars[get_level_name()] = stars
	statistics.levels_completed += 1
	
	# Update adventure manager
	var adventure_manager = get_node_or_null("/root/AdventureManager")
	if adventure_manager:
		adventure_manager.update_mission_progress("complete_level", 1)
		adventure_manager.check_achievements()
	
	level_completed.emit(stars)
	save_game_data()

func get_level_name() -> String:
	var level_names = ["Mountain Madness", "Desert Dash", "Forest Fury", "Snow Storm", "City Rush"]
	if current_level < level_names.size():
		return level_names[current_level]
	return "Unknown Level"

func add_score(points: int):
	current_score += points
	score_changed.emit(current_score)
	
	# Update adventure manager
	var adventure_manager = get_node_or_null("/root/AdventureManager")
	if adventure_manager:
		if points >= 50:  # Stunt bonus
			adventure_manager.update_mission_progress("perform_stunts", 1)

func add_coins(amount: int):
	total_coins += amount
	statistics.coins_collected += amount
	coins_changed.emit(total_coins)
	
	# Update adventure manager
	var adventure_manager = get_node_or_null("/root/AdventureManager")
	if adventure_manager:
		adventure_manager.update_mission_progress("collect_coins", amount)

func update_distance(distance: float):
	current_distance = distance
	statistics.distance_traveled += distance
	distance_changed.emit(current_distance)

func crash_vehicle():
	statistics.total_crashes += 1
	add_score(-50)
	
	# Update adventure manager
	var adventure_manager = get_node_or_null("/root/AdventureManager")
	if adventure_manager:
		# Check for perfect run mission failure
		pass
	
	UIManager.screen_shake()

func perform_stunt(bonus: int):
	statistics.total_stunts += 1
	add_score(bonus)
	
	# Update adventure manager
	var adventure_manager = get_node_or_null("/root/AdventureManager")
	if adventure_manager:
		adventure_manager.update_mission_progress("perform_stunts", 1)

func use_nitro():
	statistics.nitro_uses += 1
	
	# Update adventure manager
	var adventure_manager = get_node_or_null("/root/AdventureManager")
	if adventure_manager:
		adventure_manager.update_mission_progress("use_nitro", 1)

func get_statistic(stat_name: String) -> Variant:
	return statistics.get(stat_name, 0)

func save_game_data():
	var save_data = {
		"coins": total_coins,
		"unlocked_vehicles": unlocked_vehicles,
		"vehicle_upgrades": vehicle_upgrades,
		"current_level": current_level,
		"level_stars": level_stars,
		"statistics": statistics
	}
	
	# Save to file
	var save_file = FileAccess.open("user://save_data.json", FileAccess.WRITE)
	if save_file:
		save_file.store_string(JSON.stringify(save_data))

func load_game_data():
	# Load from file
	var save_file = FileAccess.open("user://save_data.json", FileAccess.READ)
	if save_file:
		var json_string = save_file.get_as_text()
		var json = JSON.new()
		var parse_result = json.parse(json_string)
		if parse_result == OK:
			var data = json.data
			total_coins = data.get("coins", 0)
			unlocked_vehicles = data.get("unlocked_vehicles", ["Fire Blazer"])
			vehicle_upgrades = data.get("vehicle_upgrades", {})
			current_level = data.get("current_level", 0)
			level_stars = data.get("level_stars", {})
			statistics = data.get("statistics", statistics)