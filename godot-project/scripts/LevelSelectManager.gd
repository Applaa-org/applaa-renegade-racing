extends Control
class_name LevelSelectManager

@onready var level_grid: GridContainer = $ScrollContainer/LevelGrid
@onready var total_progress: ProgressBar = $TotalProgress
@onready var back_button: Button = $BackButton
@onready var adventure_label: Label = $AdventureLabel

var level_button_scene: PackedScene = preload("res://scenes/ui/LevelButton.tscn")
var levels: Array[TrackResource] = []

func _ready():
	load_levels()
	create_level_buttons()
	update_progress_display()
	
	back_button.pressed.connect(go_back)

func load_levels():
	# Load levels from LevelManager
	var level_manager = get_node("/root/Main/Gameplay/LevelManager")
	if level_manager:
		levels = level_manager.levels

func create_level_buttons():
	# Clear existing buttons
	for child in level_grid.get_children():
		child.queue_free()
	
	# Create button for each level
	for i in range(levels.size()):
		var level = levels[i]
		var button = level_button_scene.instantiate()
		button.setup_level(level, i)
		button.level_selected.connect(_on_level_selected)
		level_grid.add_child(button)

func _on_level_selected(level_index: int):
	var level = levels[level_index]
	if level.unlocked:
		# Start the selected level
		GameManager.start_level(level_index)
		get_tree().change_scene_to_file("res://scenes/Gameplay.tscn")

func update_progress_display():
	var unlocked_count = 0
	var total_stars = 0
	var max_stars = 0
	
	for level in levels:
		if level.unlocked:
			unlocked_count += 1
		# Get stars for this level
		var stars = GameManager.level_stars.get(level.name, 0)
		total_stars += stars
		max_stars += 3
	
	# Update progress bar
	var progress = float(unlocked_count) / float(levels.size())
	total_progress.value = progress * 100
	
	# Update adventure label
	adventure_label.text = "Adventure Progress: %d/%d Levels\nTotal Stars: %d/%d" % [
		unlocked_count, levels.size(), total_stars, max_stars
	]

func go_back():
	get_tree().change_scene_to_file("res://scenes/Main.tscn")

func refresh_levels():
	load_levels()
	create_level_buttons()
	update_progress_display()