extends Node

signal score_changed(new_score: int)
signal coins_changed(new_coins: int)
signal distance_changed(new_distance: float)
signal game_over()
signal level_completed()

var current_score: int = 0
var total_coins: int = 0
var current_distance: float = 0.0
var current_level: int = 1
var player_vehicle: PlayerVehicle
var game_paused: bool = false
var game_started: bool = false

var unlocked_vehicles: Array[String] = ["Fire Blazer"]
var vehicle_upgrades: Dictionary = {}

func _ready():
	# Load saved data
	load_game_data()

func start_game(level_index: int):
	current_level = level_index
	current_score = 0
	current_distance = 0.0
	game_started = true
	game_paused = false
	get_tree().change_scene_to_file("res://scenes/Gameplay.tscn")

func pause_game():
	game_paused = not game_paused
	get_tree().paused = game_paused
	if game_paused:
		UIManager.show_pause_menu()
	else:
		UIManager.hide_pause_menu()

func add_score(points: int):
	current_score += points
	score_changed.emit(current_score)

func add_coins(amount: int):
	total_coins += amount
	coins_changed.emit(total_coins)

func update_distance(distance: float):
	current_distance = distance
	distance_changed.emit(current_distance)

func crash_vehicle():
	# Handle crash
	add_score(-50)
	# Screen shake effect
	UIManager.screen_shake()

func show_stunt_text(bonus: int, position: Vector2):
	UIManager.show_floating_text(bonus, position)

func complete_level():
	level_completed.emit()
	# Save progress
	save_game_data()

func game_over():
	game_over.emit()
	save_game_data()

func unlock_vehicle(vehicle_name: String):
	if vehicle_name not in unlocked_vehicles:
		unlocked_vehicles.append(vehicle_name)
		save_game_data()

func purchase_vehicle(vehicle_name: String, price: int):
	if total_coins >= price:
		total_coins -= price
		unlock_vehicle(vehicle_name)
		return true
	return false

func save_game_data():
	var save_data = {
		"coins": total_coins,
		"unlocked_vehicles": unlocked_vehicles,
		"vehicle_upgrades": vehicle_upgrades,
		"current_level": current_level
	}
	# Save to file (simplified)
	pass

func load_game_data():
	# Load from file (simplified)
	pass