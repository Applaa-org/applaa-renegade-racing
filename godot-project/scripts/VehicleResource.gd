extends Resource
class_name VehicleResource

@export var name: String
@export var type: String  # car, monster_truck, bike
@export var speed: float
@export var acceleration: float
@export var nitro_power: float
@export var theme: String
@export var vehicle_texture: Texture2D
@export var unlocked: bool = false
@export var price: int = 0