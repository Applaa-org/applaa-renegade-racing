extends CanvasLayer

signal start_button_pressed
signal pause_button_pressed
signal resume_button_pressed
signal restart_button_pressed
signal vehicle_selected(vehicle_name: String)

@onready var start_screen = $StartScreen
@onready var level_select_screen = $LevelSelectScreen
@onready var garage_screen = $GarageScreen
@onready var settings_screen = $SettingsScreen
@onready var game_hud = $GameHUD
@onready var pause_menu = $PauseMenu
@onready var game_over_screen = $GameOverScreen
@onready var level_complete_screen = $LevelCompleteScreen

@onready var score_label = $GameHUD/ScoreLabel
@onready var coin_label = $GameHUD/CoinLabel
@onready var speed_bar = $GameHUD/SpeedBar
@onready var nitro_bar = $GameHUD/NitroBar
@onready var distance_label = $GameHUD/DistanceLabel
@onready var pause_button = $GameHUD/PauseButton

func _ready():
	# Connect button signals
	connect_ui_signals()
	
	# Show start screen initially
	show_start_screen()

func connect_ui_signals():
	# Start screen
	if start_screen:
		start_screen.start_button.pressed.connect(_on_start_button_pressed)
		start_screen.level_select_button.pressed.connect(_on_level_select_button_pressed)
		start_screen.garage_button.pressed.connect(_on_garage_button_pressed)
		start_screen.settings_button.pressed.connect(_on_settings_button_pressed)
	
	# Pause menu
	if pause_menu:
		pause_menu.resume_button.pressed.connect(_on_resume_button_pressed)
		pause_menu.restart_button.pressed.connect(_on_restart_button_pressed)
		pause_menu.main_menu_button.pressed.connect(_on_main_menu_button_pressed)
	
	# Game HUD
	if pause_button:
		pause_button.pressed.connect(_on_pause_button_pressed)

func show_start_screen():
	hide_all_screens()
	if start_screen:
		start_screen.visible = true

func show_level_select():
	hide_all_screens()
	if level_select_screen:
		level_select_screen.visible = true
		level_select_screen.populate_levels()

func show_garage():
	hide_all_screens()
	if garage_screen:
		garage_screen.visible = true
		garage_screen.populate_vehicles()

func show_settings():
	hide_all_screens()
	if settings_screen:
		settings_screen.visible = true

func show_game_ui():
	hide_all_screens()
	if game_hud:
		game_hud.visible = true

func show_pause_menu():
	if pause_menu:
		pause_menu.visible = true

func hide_pause_menu():
	if pause_menu:
		pause_menu.visible = false

func show_game_over_screen():
	hide_all_screens()
	if game_over_screen:
		game_over_screen.visible = true
		game_over_screen.update_stats()

func show_level_complete_screen(score: int):
	hide_all_screens()
	if level_complete_screen:
		level_complete_screen.visible = true
		level_complete_screen.update_score(score)

func hide_all_screens():
	if start_screen:
		start_screen.visible = false
	if level_select_screen:
		level_select_screen.visible = false
	if garage_screen:
		garage_screen.visible = false
	if settings_screen:
		settings_screen.visible = false
	if game_hud:
		game_hud.visible = false
	if pause_menu:
		pause_menu.visible = false
	if game_over_screen:
		game_over_screen.visible = false
	if level_complete_screen:
		level_complete_screen.visible = false

func update_score(new_score: int):
	if score_label:
		score_label.text = "Score: %d" % new_score

func update_coin_count(new_coins: int):
	if coin_label:
		coin_label.text = "Coins: %d" % new_coins

func update_speed_bar(speed: float, max_speed: float):
	if speed_bar:
		var percentage = speed / max_speed
		speed_bar.value = percentage

func update_nitro_bar(nitro_amount: float):
	if nitro_bar:
		nitro_bar.value = nitro_amount / 100.0

func update_distance(distance: float):
	if distance_label:
		distance_label.text = "Distance: %dm" % int(distance)

# Signal handlers
func _on_start_button_pressed():
	start_button_pressed.emit()

func _on_level_select_button_pressed():
	show_level_select()

func _on_garage_button_pressed():
	show_garage()

func _on_settings_button_pressed():
	show_settings()

func _on_pause_button_pressed():
	pause_button_pressed.emit()

func _on_resume_button_pressed():
	resume_button_pressed.emit()

func _on_restart_button_pressed():
	restart_button_pressed.emit()

func _on_main_menu_button_pressed():
	show_start_screen()