extends Button
class_name LevelButton

signal level_selected(level_index: int)

var level_data

<applaa-write path="godot-project/scripts/ui/LevelButton.gd" description="Creating LevelButton script">
extends Button
class_name LevelButton

signal level_selected(level_index: int)

var level_data: TrackResource
var level_index: int
var stars_earned: int = 0

@onready var level_name_label: Label = $LevelName
@onready var difficulty_label: Label = $Difficulty
@onready var stars_container: HBoxContainer = $Stars
@onready var lock_icon: TextureRect = $LockIcon

func setup_level(level: TrackResource, index: int):
	level_data = level
	level_index = index
	
	# Update UI elements
	level_name_label.text = level.name
	difficulty_label.text = level.difficulty.capitalize()
	
	# Load stars from GameManager
	stars_earned = GameManager.level_stars.get(level.name, 0)
	update_stars_display()
	
	# Update button state
	if level.unlocked:
		disabled = false
		lock_icon.visible = false
		update_button_style(true)
	else:
		disabled = true
		lock_icon.visible = true
		update_button_style(false)
	
	# Connect button signal
	pressed.connect(_on_button_pressed)

func update_stars_display():
	var star_textures = [
		preload("res://assets/ui/star_empty.png"),
		preload("res://assets/ui/star_bronze.png"),
		preload("res://assets/ui/star_silver.png"),
		preload("res://assets/ui/star_gold.png")
	]
	
	var stars = stars_container.get_children()
	for i in range(stars.size()):
		var star = stars[i] as TextureRect
		if i < stars_earned:
			star.texture = star_textures[stars_earned]
		else:
			star.texture = star_textures[0]

func update_button_style(unlocked: bool):
	var style_box = StyleBoxFlat.new()
	
	if unlocked:
		# Unlocked level - colorful gradient
		style_box.bg_color = Color(0.2, 0.6, 1.0, 0.8)
		style_box.border_width_left = 3
		style_box.border_width_right = 3
		style_box.border_width_top = 3
		style_box.border_width_bottom = 3
		style_box.border_color = Color(1.0, 0.8, 0.0, 1.0)
	else:
		# Locked level - grayed out
		style_box.bg_color = Color(0.3, 0.3, 0.3, 0.5)
		style_box.border_width_left = 2
		style_box.border_width_right = 2
		style_box.border_width_top = 2
		style_box.border_width_bottom = 2
		style_box.border_color = Color(0.5, 0.5, 0.5, 1.0)
	
	add_theme_stylebox_override("normal", style_box)

func _on_button_pressed():
	if level_data.unlocked:
		level_selected.emit(level_index)