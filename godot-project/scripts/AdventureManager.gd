extends Node
class_name AdventureManager

signal daily_mission_completed(mission: Dictionary)
signal achievement_unlocked(achievement: Dictionary)
signal adventure_reward_earned(reward: Dictionary)

var daily_missions: Array[Dictionary] = []
var achievements: Array[Dictionary] = []
var adventure_level: int = 1
var adventure_xp: int = 0
var adventure_rewards: Array[Dictionary] = []

func _ready():
	load_adventure_data()
	generate_daily_missions()
	load_achievements()

func load_adventure_data():
	# Load saved adventure data
	var save_file = FileAccess.open("user://adventure_save.json", FileAccess.READ)
	if save_file:
		var json_string = save_file.get_as_text()
		var json = JSON.new()
		var parse_result = json.parse(json_string)
		if parse_result == OK:
			var data = json.data
			adventure_level = data.get("adventure_level", 1)
			adventure_xp = data.get("adventure_xp", 0)
			daily_missions = data.get("daily_missions", [])
			achievements = data.get("achievements", [])

func generate_daily_missions():
	# Generate new daily missions
	daily_missions.clear()
	
	var mission_types = [
		{"type": "collect_coins", "description": "Collect %d coins", "target": 50, "reward": 100},
		{"type": "complete_level", "description": "Complete %d levels", "target": 3, "reward": 150},
		{"type": "perform_stunts", "description": "Perform %d stunts", "target": 10, "reward": 200},
		{"type": "use_nitro", "description": "Use nitro %d times", "target": 20, "reward": 120},
		{"type": "perfect_run", "description": "Complete %d levels without crashing", "target": 2, "reward": 300}
	]
	
	# Select 3 random missions
	for i in range(3):
		var mission_data = mission_types[randi() % mission_types.size()].duplicate()
		mission_data["progress"] = 0
		mission_data["completed"] = false
		mission_data["id"] = "mission_" + str(i)
		daily_missions.append(mission_data)

func load_achievements():
	# Load achievement definitions
	achievements = [
		{"id": "first_win", "name": "First Victory", "description": "Win your first race", "unlocked": false, "xp_reward": 50},
		{"id": "coin_collector", "name": "Coin Collector", "description": "Collect 500 coins total", "unlocked": false, "xp_reward": 100},
		{"id": "stunt_master", "name": "Stunt Master", "description": "Perform 100 stunts", "unlocked": false, "xp_reward": 150},
		{"id": "speed_demon", "name": "Speed Demon", "description": "Reach maximum speed in all vehicles", "unlocked": false, "xp_reward": 200},
		{"id": "adventure_complete", "name": "Adventure Complete", "description": "Complete all levels", "unlocked": false, "xp_reward": 500},
		{"id": "perfect_adventure", "name": "Perfect Adventure", "description": "Get 3 stars on all levels", "unlocked": false, "xp_reward": 1000}
	]

func update_mission_progress(mission_type: String, amount: int = 1):
	for mission in daily_missions:
		if not mission.completed and mission.type == mission_type:
			mission.progress += amount
			if mission.progress >= mission.target:
				complete_mission(mission)

func complete_mission(mission: Dictionary):
	mission.completed = true
	GameManager.add_coins(mission.reward)
	add_adventure_xp(50)
	daily_mission_completed.emit(mission)
	save_adventure_data()

func check_achievements():
	# Check various achievement conditions
	var total_coins = GameManager.total_coins
	var total_stunts = GameManager.get_statistic("total_stunts")
	var levels_completed = GameManager.get_statistic("levels_completed")
	var vehicles_unlocked = GameManager.unlocked_vehicles.size()
	
	# Check coin collector achievement
	if total_coins >= 500:
		unlock_achievement("coin_collector")
	
	# Check stunt master achievement
	if total_stunts >= 100:
		unlock_achievement("stunt_master")
	
	# Check adventure complete achievement
	if levels_completed >= 5:
		unlock_achievement("adventure_complete")
	
	# Check speed demon achievement
	if vehicles_unlocked >= 5:
		unlock_achievement("speed_demon")

func unlock_achievement(achievement_id: String):
	for achievement in achievements:
		if achievement.id == achievement_id and not achievement.unlocked:
			achievement.unlocked = true
			add_adventure_xp(achievement.xp_reward)
			achievement_unlocked.emit(achievement)
			save_adventure_data()

func add_adventure_xp(xp_amount: int):
	adventure_xp += xp_amount
	
	# Check for level up
	var xp_needed = adventure_level * 100
	if adventure_xp >= xp_needed:
		adventure_level += 1
		adventure_xp -= xp_needed
		grant_level_reward()

func grant_level_reward():
	# Grant rewards for leveling up
	var reward = {
		"type": "level_up",
		"level": adventure_level,
		"coins": adventure_level * 50,
		"unlock": get_level_unlock()
	}
	
	adventure_rewards.append(reward)
	GameManager.add_coins(reward.coins)
	
	if reward.unlock:
		GameManager.unlock_vehicle(reward.unlock)
	
	adventure_reward_earned.emit(reward)

func get_level_unlock() -> String:
	# Unlock vehicles at certain levels
	match adventure_level:
		2: return "Police Pursuit"
		3: return "Dragon Fury"
		4: return "Tech Racer"
		5: return "Neon Speeder"
		_: return ""

func get_mission_progress() -> Array[Dictionary]:
	return daily_missions

func get_achievement_progress() -> Array[Dictionary]:
	return achievements

func get_adventure_stats() -> Dictionary:
	return {
		"level": adventure_level,
		"xp": adventure_xp,
		"xp_needed": adventure_level * 100,
		"total_missions_completed": get_completed_missions_count(),
		"total_achievements": achievements.size(),
		"unlocked_achievements": get_unlocked_achievements_count()
	}

func get_completed_missions_count() -> int:
	var count = 0
	for mission in daily_missions:
		if mission.completed:
			count += 1
	return count

func get_unlocked_achievements_count() -> int:
	var count = 0
	for achievement in achievements:
		if achievement.unlocked:
			count += 1
	return count

func save_adventure_data():
	var save_data = {
		"adventure_level": adventure_level,
		"adventure_xp": adventure_xp,
		"daily_missions": daily_missions,
		"achievements": achievements
	}
	
	var save_file = FileAccess.open("user://adventure_save.json", FileAccess.WRITE)
	if save_file:
		save_file.store_string(JSON.stringify(save_data))