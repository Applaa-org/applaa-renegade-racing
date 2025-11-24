extends CanvasLayer

@onready var score_label: Label = $GameUI/ScoreLabel
@onready var coins_label: Label = $GameUI/CoinsLabel
@onready var distance_label: Label = $GameUI/DistanceLabel
@onready var speed_bar: ProgressBar = $GameUI/SpeedBar
@onready var nitro_bar: ProgressBar = $GameUI/NitroBar
@onready var pause_button: Button = $GameUI/PauseButton
@onready var start_screen: Control = $StartScreen
@onready var level_select: Control = $LevelSelect
@onready var garage: Control = $Garage
@onready var pause_menu: Control = $PauseMenu
@onready var game_over_screen: Control = $GameOverScreen
@onready var victory_screen: Control = $VictoryScreen

var floating_text_scene: PackedScene

func _ready():
	# Connect signals
	GameManager.score_changed.connect(_on_score_changed)
	GameManager.coins_changed.connect(_on_coins_changed)
	GameManager.distance_changed.connect(_on_distance_changed)
	
	# Connect button signals
	pause_button.pressed.connect(GameManager.pause_game)
	
	# Hide all screens initially
	hide_all_screens()
	show_start_screen()

func hide_all_screens():
	start_screen.visible = false
	level_select.visible = false
	garage.visible = false
	pause_menu.visible = false
	game_over_screen.visible = false
	victory_screen.visible = false
	$GameUI.visible = false

func show_start_screen():
	hide_all_screens()
	start_screen.visible = true

func show_level_select():
	hide_all_screens()
	level_select.visible = true

func show_garage():
	hide_all_screens()
	garage.visible = true

func show_game_ui():
	hide_all_screens()
	$GameUI.visible = true

func show_pause_menu():
	pause_menu.visible = true

func hide_pause_menu():
	pause_menu.visible = false

func show_game_over():
	hide_all_screens()
	game_over_screen.visible = true

func show_victory():
	hide_all_screens()
	victory_screen.visible = true

func _on_score_changed(new_score: int):
	score_label.text = "Score: " + str(new_score)

func _on_coins_changed(new_coins: int):
	coins_label.text = "Coins: " + str(new_coins)

func _on_distance_changed(new_distance: float):
	distance_label.text = "Distance: " + str(int(new_distance)) + "m"

func update_speed_bar(speed: float, max_speed: float):
	speed_bar.value = (speed / max_speed) * 100

func update_nitro_bar(duration: float, max_duration: float):
	nitro_bar.value = (duration / max_duration) * 100

func show_floating_text(text: String, position: Vector2):
	var floating_text = Label.new()
	floating_text.text = text
	floating_text.position = position
	floating_text.add_theme_font_size_override("font_size", 24)
	floating_text.add_theme_color_override("font_color", Color.YELLOW)
	add_child(floating_text)
	
	# Animate floating up
	var tween = create_tween()
	tween.tween_property(floating_text, "position:y", position.y - 50, 1.0)
	tween.tween_property(floating_text, "modulate:a", 0.0, 1.0)
	tween.tween_callback(floating_text.queue_free)

func screen_shake():
	# Camera shake effect
	var camera = get_viewport().get_camera_2d()
	if camera:
		var tween = create_tween()
		tween.set_loops(3)
		tween.tween_property(camera, "offset:x", 10, 0.1)
		tween.tween_property(camera, "offset:x", -10, 0.1)