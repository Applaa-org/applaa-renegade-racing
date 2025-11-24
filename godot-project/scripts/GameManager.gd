extends Node

signal game_started
signal game_paused
signal game_resumed
signal game_over
signal level_completed
def signal score_updated(new_score: int)
signal coins_updated(new_coins: int)
signal vehicle_unlocked(vehicle_name: String)

@export var current_level: int = 0
@export var current_vehicle: String = "Fire Blazer"
@export var total_score: int = 0
@export var total_coins: int = 0
@export var unlocked_vehicles: Array[String] = ["Fire Blazer"]

var is_game_active: bool = false
var is_paused: bool = false
var level_data: Dictionary = {}
var player_instance: PlayerVehicle

@onready var ui_manager = $UIManager
@onready var level_manager = $LevelManager
@onready var audio_manager = $AudioManager

func _ready():
	# Load saved game data
	load_game_data()
	
	# Connect UI signals
	if ui_manager:
		ui_manager.start_button_pressed.connect(_on_start_pressed)
		ui_manager.pause_button_pressed.connect(_on_pause_pressed)
		ui_manager.resume_button_pressed.connect(_on_resume_pressed)
		ui_manager.restart_button_pressed.connect(_on_restart_pressed)
		ui_manager.vehicle_selected.connect(_on_vehicle_selected)

func _process(_delta):
	# Handle pause input
	if Input.is_action_just_pressed("pause") and is_game_active:
		if is_paused:
			resume_game()
		else:
			pause_game()

func start_game(level_index: int = 0):
	current_level = level_index
	is_game_active = true
	is_paused = false
	
	# Load level
	if level_manager:
		level_data = level_manager.load_level(current_level)
		setup_level()
	
	# Spawn player
	spawn_player()
	
	# Show game UI
	if ui_manager:
		ui_manager.show_game_ui()
	
	game_started.emit()
	
	if audio_manager:
		audio_manager.play_game_music()

func setup_level():
	# Setup level based on level_data
	if level_data.has("background"):
		# Set background
		pass
	
	if level_data.has("obstacles"):
		# Spawn obstacles
		pass
	
	if level_data.has("coins"):
		# Spawn coins
		pass
	
	if level_data.has("powerups"):
		# Spawn powerups
		pass

func spawn_player():
	# Remove existing player
	if player_instance:
		player_instance.queue_free()
	
	# Create new player
	var player_scene = preload("res://scenes/Player.tscn")
	player_instance = player_scene.instantiate()
	
	# Set vehicle data
	var vehicle_data = get_vehicle_data(current_vehicle)
	player_instance.vehicle_data = vehicle_data
	
	# Connect player signals
	player_instance.coin_collected.connect(_on_coin_collected)
	player_instance.stunt_performed.connect(_on_stunt_performed)
	player_instance.crash_occurred.connect(_on_crash_occurred)
	
	# Add to scene
	get_tree().current_scene.add_child(player_instance)
	player_instance.global_position = Vector2(400, 500)

func get_vehicle_data(vehicle_name: String) -> VehicleData:
	# Load vehicle data from resources
	var vehicle_path = "res://data/vehicles/%s.tres" % vehicle_name
	if ResourceLoader.exists(vehicle_path):
		return load(vehicle_path)
	
	# Return default vehicle data
	var default_data = VehicleData.new()
	default_data.name = vehicle_name
	default_data.speed = 8
	default_data.acceleration = 1.2
	default_data.nitro_power = 1.5
	default_data.theme = "fire"
	return default_data

func pause_game():
	if not is_game_active or is_paused:
		return
	
	is_paused = true
	get_tree().paused = true
	
	if ui_manager:
		ui_manager.show_pause_menu()
	
	if audio_manager:
		audio_manager.pause_music()
	
	game_paused.emit()

func resume_game():
	if not is_paused:
		return
	
	is_paused = false
	get_tree().paused = false
	
	if ui_manager:
		ui_manager.hide_pause_menu()
	
	if audio_manager:
		audio_manager.resume_music()
	
	game_resumed.emit()

func restart_game():
	# Reset game state
	total_score = 0
	is_game_active = false
	is_paused = false
	
	# Restart current level
	start_game(current_level)

func complete_level():
	# Calculate level score
	var level_score = calculate_level_score()
	total_score += level_score
	
	# Unlock next level
	if current_level < level_manager.get_level_count() - 1:
		current_level += 1
	
	# Save progress
	save_game_data()
	
	level_completed.emit()
	
	# Show completion screen
	if ui_manager:
		ui_manager.show_level_complete_screen(level_score)

func game_over():
	is_game_active = false
	
	# Save progress
	save_game_data()
	
	game_over.emit()
	
	# Show game over screen
	if ui_manager:
		ui_manager.show_game_over_screen()

func calculate_level_score() -> int:
	var base_score = 1000
	var time_bonus = max(0, 500 - int(Time.get_ticks_msec() / 1000))
	var stunt_bonus = 0
	
	return base_score + time_bonus + stunt_bonus

func _on_coin_collected(value: int):
	total_coins += value
	coins_updated.emit(total_coins)
	
	# Update UI
	if ui_manager:
		ui_manager.update_coin_count(total_coins)
	
	# Play sound
	if audio_manager:
		audio_manager.play_coin_sound()

func _on_stunt_performed(stunt_type: String):
	var bonus = 0
	match stunt_type:
		"jump":
			bonus = 25
		"perfect_landing":
			bonus = 50
		"flip":
			bonus = 100
		"nitro_stunt":
			bonus = 75
	
	total_score += bonus
	score_updated.emit(total_score)
	
	# Update UI
	if ui_manager:
		ui_manager.update_score(total_score)
	
	# Play sound
	if audio_manager:
		audio_manager.play_stunt_sound()

func _on_crash_occurred():
	# Reduce score
	total_score = max(0, total_score - 100)
	score_updated.emit(total_score)
	
	# Play crash sound
	if audio_manager:
		audio_manager.play_crash_sound()

func _on_start_pressed():
	start_game()

func _on_pause_pressed():
	pause_game()

func _on_resume_pressed():
	resume_game()

func _on_restart_pressed():
	restart_game()

func _on_vehicle_selected(vehicle_name: String):
	current_vehicle = vehicle_name
	if player_instance:
		var vehicle_data = get_vehicle_data(vehicle_name)
		player_instance.apply_vehicle_data()

func save_game_data():
	var save_data = {
		"total_score": total_score,
		"total_coins": total_coins,
		"current_level": current_level,
		"current_vehicle": current_vehicle,
		"unlocked_vehicles": unlocked_vehicles
	}
	
	# Save to file (implementation depends on platform)
	pass

func load_game_data():
	# Load saved game data (implementation depends on platform)
	pass

func unlock_vehicle(vehicle_name: String):
	if not vehicle_name in unlocked_vehicles:
		unlocked_vehicles.append(vehicle_name)
		vehicle_unlocked.emit(vehicle_name)
		save_game_data()