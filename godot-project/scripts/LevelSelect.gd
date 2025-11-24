extends Control
class_name LevelSelect

@onready var level_grid: GridContainer = $ScrollContainer/LevelGrid
@onready var coins_label: Label = $Header/CoinsLabel
@onready var back_button: Button = $Header/BackButton

var level_button_scene: PackedScene = preload("res://scenes/ui/LevelButton.tscn")
var levels_data: Array[TrackResource]

func _ready():
	# Load levels data
	load_levels_data()
	
	# Create level buttons
	create_level_buttons()
	
	# Update UI
	update_ui()
	
	# Connect signals
	back_button.pressed.connect(_on_back_pressed)

func load_levels_data():
	# Load all track resources
	var level_resources = [
		preload("res://assets/levels/mountain_madness.tres"),
		preload("res://assets/levels/desert_dash.tres"),
		preload("res://assets/levels/forest_fury.tres"),
		preload("res://assets/levels/snow_storm.tres"),
		preload("res://assets/levels/city_rush.tres"),
		preload("res://assets/levels/volcano_escape.tres"),
		preload("res://assets/levels/ice_cave.tres"),
		preload("res://assets/levels/jungle_adventure.tres"),
		preload("res://assets/levels/sky_islands.tres"),
		preload("res://assets/levels/cosmic_speedway.tres")
	]
	
	levels_data = level_resources

func create_level_buttons():
	# Clear existing buttons
	for child in level_grid.get_children():
		child.queue_free()
	
	# Create button for each level
	for i in range(levels_data.size()):
		var level_data = levels_data[i]
		var level_button = level_button_scene.instantiate()
		
		# Setup button
		level_button.setup_level(i + 1, level_data)
		level_button.level_selected.connect(_on_level_selected)
		
		level_grid.add_child(level_button)

func _on_level_selected(level_index: int):
	# Check if level is unlocked
	if is_level_unlocked(level_index):
		GameManager.start_game(level_index)
	else:
		# Show locked message
		show_locked_message(level_index)

func is_level_unlocked(level_index: int) -> bool:
	# First level is always unlocked
	if level_index == 0:
		return true
	
	# Check if previous level is completed
	var previous_level = GameManager.get_level_completion(level_index - 1)
	return previous_level.completed

func show_locked_message(level_index: int):
	var level_data = levels_data[level_index]
	var required_coins = level_data.required_coins
	
	if GameManager.total_coins >= required_coins:
		# Offer to unlock
		var confirm_dialog = ConfirmationDialog.new()
		confirm_dialog.dialog_text = "Unlock this level for {0} coins?".format([required_coins])
		confirm_dialog.confirmed.connect(_on_unlock_confirmed.bind(level_index, required_coins))
		add_child(confirm_dialog)
		confirm_dialog.popup_centered()
	else:
		# Show not enough coins message
		var message_dialog = AcceptDialog.new()
		message_dialog.dialog_text = "Need {0} coins to unlock this level!\nYou have {1} coins.".format([required_coins, GameManager.total_coins])
		add_child(message_dialog)
		message_dialog.popup_centered()

func _on_unlock_confirmed(level_index: int, cost: int):
	if GameManager.purchase_level(level_index, cost):
		# Refresh level buttons
		create_level_buttons()
		update_ui()

func _on_back_pressed():
	UIManager.show_start_screen()

func update_ui():
	coins_label.text = "Coins: " + str(GameManager.total_coins)