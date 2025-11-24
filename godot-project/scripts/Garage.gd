extends Control
class_name Garage

@onready var vehicle_grid: GridContainer = $ScrollContainer/VehicleGrid
@onready var selected_vehicle_label: Label = $Header/SelectedVehicleLabel
@onready var coins_label: Label = $Header/CoinsLabel
@onready var upgrade_panel: Control = $UpgradePanel
@onready var back_button: Button = $Header/BackButton

var vehicle_button_scene: PackedScene = preload("res://scenes/ui/VehicleButton.tscn")
var available_vehicles: Array[VehicleResource] = []
var selected_vehicle: VehicleResource
var vehicle_upgrades: Dictionary = {}

func _ready():
	# Load vehicles
	load_available_vehicles()
	
	# Create vehicle buttons
	create_vehicle_buttons()
	
	# Setup upgrade panel
	setup_upgrade_panel()
	
	# Update UI
	update_ui()
	
	# Connect signals
	back_button.pressed.connect(_on_back_pressed)

func load_available_vehicles():
	# Load all vehicle resources
	var vehicle_resources = [
		preload("res://assets/vehicles/fire_blazer.tres"),
		preload("res://assets/vehicles/police_pursuit.tres"),
		preload("res://assets/vehicles/dragon_fury.tres"),
		preload("res://assets/vehicles/tech_racer.tres"),
		preload("res://assets/vehicles/neon_speeder.tres"),
		preload("res://assets/vehicles/thunder_truck.tres"),
		preload("res://assets/vehicles/ice_breaker.tres"),
		preload("res://assets/vehicles/toxic_tanker.tres"),
		preload("res://assets/vehicles/solar_racer.tres"),
		preload("res://assets/vehicles/shadow_bike.tres")
	]
	
	available_vehicles = vehicle_resources
	
	# Set default selected vehicle
	if available_vehicles.size() > 0:
		selected_vehicle = available_vehicles[0]

func create_vehicle_buttons():
	# Clear existing buttons
	for child in vehicle_grid.get_children():
		child.queue_free()
	
	# Create button for each vehicle
	for vehicle in available_vehicles:
		var vehicle_button = vehicle_button_scene.instantiate()
		
		# Setup button
		vehicle_button.setup_vehicle(vehicle)
		vehicle_button.vehicle_selected.connect(_on_vehicle_selected)
		
		vehicle_grid.add_child(vehicle_button)

func _on_vehicle_selected(vehicle: VehicleResource):
	selected_vehicle = vehicle
	update_selected_vehicle_display()
	update_upgrade_panel()

func update_selected_vehicle_display():
	selected_vehicle_label.text = "Selected: " + selected_vehicle.name

func setup_upgrade_panel():
	# Create upgrade buttons for each upgrade type
	var upgrade_types = [
		VehicleUpgrade.UpgradeType.SPEED,
		VehicleUpgrade.UpgradeType.ACCELERATION,
		VehicleUpgrade.UpgradeType.NITRO_POWER,
		VehicleUpgrade.UpgradeType.NITRO_DURATION,
		VehicleUpgrade.UpgradeType.JUMP_POWER
	]
	
	for upgrade_type in upgrade_types:
		var upgrade = VehicleUpgrade.new()
		upgrade.upgrade_type = upgrade_type
		upgrade.base_value = get_base_value_for_type(upgrade_type)
		
		vehicle_upgrades[upgrade_type] = upgrade

func get_base_value_for_type(upgrade_type: VehicleUpgrade.UpgradeType) -> float:
	match upgrade_type:
		VehicleUpgrade.UpgradeType.SPEED:
			return selected_vehicle.speed
		VehicleUpgrade.UpgradeType.ACCELERATION:
			return selected_vehicle.acceleration
		VehicleUpgrade.UpgradeType.NITRO_POWER:
			return selected_vehicle.nitro_power
		VehicleUpgrade.UpgradeType.NITRO_DURATION:
			return 3.0
		VehicleUpgrade.UpgradeType.JUMP_POWER:
			return 500.0
		_:
			return 1.0

func update_upgrade_panel():
	# Clear existing upgrade buttons
	for child in upgrade_panel.get_children():
		if child is Button:
			child.queue_free()
	
	# Create upgrade buttons
	var y_offset = 50
	for upgrade_type in vehicle_upgrades:
		var upgrade = vehicle_upgrades[upgrade_type]
		var upgrade_button = Button.new()
		
		upgrade_button.text = upgrade.get_upgrade_description()
		upgrade_button.position = Vector2(10, y_offset)
		upgrade_button.size = Vector2(300, 40)
		
		if upgrade.can_upgrade():
			upgrade_button.text += "\nCost: " + str(upgrade.get_upgrade_cost()) + " coins"
			upgrade_button.pressed.connect(_on_upgrade_pressed.bind(upgrade))
		else:
			upgrade_button.text += "\nMAX LEVEL"
			upgrade_button.disabled = true
		
		upgrade_panel.add_child(upgrade_button)
		y_offset += 50

func _on_upgrade_pressed(upgrade: VehicleUpgrade):
	var cost = upgrade.get_upgrade_cost()
	if GameManager.total_coins >= cost:
		GameManager.total_coins -= cost
		upgrade.upgrade()
		update_upgrade_panel()
		update_ui()
	else:
		# Show not enough coins message
		UIManager.show_not_enough_coins()

func _on_back_pressed():
	UIManager.show_start_screen()

func update_ui():
	coins_label.text = "Coins: " + str(GameManager.total_coins)