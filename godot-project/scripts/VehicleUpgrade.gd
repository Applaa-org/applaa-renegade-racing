extends Resource
class_name VehicleUpgrade

enum UpgradeType {
	SPEED,
	ACCELERATION,
	NITRO_POWER,
	NITRO_DURATION,
	SHIELD_STRENGTH,
	JUMP_POWER,
	COIN_MAGNET
}

@export var upgrade_type: UpgradeType
@export var level: int = 0
@export var max_level: int = 5
@export var base_value: float
@export var upgrade_multiplier: float = 1.2
@export var cost_per_level: int = 100

func get_current_value() -> float:
	return base_value * pow(upgrade_multiplier, level)

func get_next_level_value() -> float:
	if level >= max_level:
		return get_current_value()
	return base_value * pow(upgrade_multiplier, level + 1)

func get_upgrade_cost() -> int:
	if level >= max_level:
		return 0
	return cost_per_level * (level + 1)

func can_upgrade() -> bool:
	return level < max_level

func upgrade() -> bool:
	if can_upgrade():
		level += 1
		return true
	return false

func get_upgrade_description() -> String:
	match upgrade_type:
		UpgradeType.SPEED:
			return "Max Speed: {0} → {1}".format([get_current_value(), get_next_level_value()])
		UpgradeType.ACCELERATION:
			return "Acceleration: {0} → {1}".format([get_current_value(), get_next_level_value()])
		UpgradeType.NITRO_POWER:
			return "Nitro Power: {0} → {1}".format([get_current_value(), get_next_level_value()])
		UpgradeType.NITRO_DURATION:
			return "Nitro Duration: {0}s → {1}s".format([get_current_value(), get_next_level_value()])
		UpgradeType.SHIELD_STRENGTH:
			return "Shield Strength: {0} → {1}".format([get_current_value(), get_next_level_value()])
		UpgradeType.JUMP_POWER:
			return "Jump Power: {0} → {1}".format([get_current_value(), get_next_level_value()])
		UpgradeType.COIN_MAGNET:
			return "Coin Magnet Range: {0} → {1}".format([get_current_value(), get_next_level_value()])
		_:
			return "Upgrade Level {0} → {1}".format([level, level + 1])