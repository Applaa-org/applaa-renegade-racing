extends Resource
class_name TrackResource

@export var name: String
@export var background: String
@export var difficulty: String
@export var length: float
@export var coins: int
@export var obstacles: Array[String]
@export var unlocked: bool = false
@export var required_level: int = 1