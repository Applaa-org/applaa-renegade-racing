extends Node
class_name AdventureManager

signal adventure_event_started(event_data: Dictionary)
signal adventure_event_completed(event_data: Dictionary)
signal daily_mission_updated(mission_data: Dictionary)

var current_adventure_event: Dictionary = {}
var daily_missions: Array[Dictionary] = []
var adventure_progress: Dictionary = {}
var special_challenges: Array[Dictionary] = []

func _ready():
	# Initialize daily missions
	generate_daily_missions()
	
	# Load adventure progress
	load_adventure_progress()

func generate_daily_missions():
	daily_missions.clear()
	
	var mission_types = [
		{"type": "collect_coins", "target": 100, "reward": 50, "description": "Collect 100 coins"},
		{"type": "perform_stunts", "target": 10, "reward": 75, "description": "Perform 10 stunts"},
		{"type": "reach_distance", "target": 2000, "reward": 100, "description": "Travel 2000m"},
		{"type": "crash_obstacles", "target": 5, "reward": 25, "description": "Crash 5 obstacles"},
		{"type": "use_nitro", "target": 20, "reward": 40, "description": "Use nitro 20 times"},
		{"type": "perfect_run", "target": 1, "reward": 150, "description": "Complete a level without crashing"}
	]
	
	# Generate 3 random daily missions
	for i in range(3):
		var mission = mission_types[randi() % mission_types.size()].duplicate()
		mission.id = "daily_" + str(i)
		mission.progress = 0
		mission.completed = false
		daily_missions.append(mission)

func update_mission_progress(mission_type: String, amount: int = 1):
	for mission in daily_missions:
		if mission.type == mission_type and not mission.completed:
			mission.progress += amount
			if mission.progress >= mission.target:
				mission.completed = true
				complete_mission(mission)
	
	daily_mission_updated.emit(get_current_missions())

func complete_mission(mission: Dictionary):
	# Award reward
	GameManager.add_coins(mission.reward)
	
	# Show completion notification
	UIManager.show_mission_complete(mission)
	
	# Save progress
	save_adventure_progress()

func get_current_missions() -> Dictionary:
	return {
		"missions": daily_missions,
		"completed_count": daily_missions.filter(func(m): return m.completed).size(),
		"total_count": daily_missions.size()
	}

func start_adventure_event(event_type: String):
	var event_data = generate_adventure_event(event_type)
	current_adventure_event = event_data
	adventure_event_started.emit(event_data)

func generate_adventure_event(event_type: String) -> Dictionary:
	var events = {
		"coin_rain": {
			"type": "coin_rain",
			"duration": 30,
			"description": "Coin Rain! Extra coins appear!",
			"effect": "double_coins"
		},
		"nitro_storm": {
			"type": "nitro_storm",
			"duration": 20,
			"description": "Nitro Storm! Unlimited nitro!",
			"effect": "unlimited_nitro"
		},
		"shield_blessing": {
			"type": "shield_blessing",
			"duration": 25,
			"description": "Shield Blessing! Start with shield!",
			"effect": "auto_shield"
		},
		"speed_demon": {
			"type": "speed_demon",
			"duration": 15,
			"description": "Speed Demon! 2x speed multiplier!",
			"effect": "double_speed"
		}
	}
	
	return events.get(event_type, events["coin_rain"])

func complete_adventure_event():
	if current_adventure_event.has("reward"):
		GameManager.add_coins(current_adventure_event.reward)
	
	adventure_event_completed.emit(current_adventure_event)
	current_adventure_event.clear()

func generate_special_challenge() -> Dictionary:
	var challenges = [
		{
			"type": "time_trial",
			"name": "Lightning Run",
			"description": "Complete the level in under 60 seconds!",
			"reward_coins": 200,
			"reward_xp": 100
		},
		{
			"type": "coin_master",
			"name": "Coin Collector",
			"description": "Collect all coins in the level!",
			"reward_coins": 150,
			"reward_xp": 75
		},
		{
			"type": "stunt_king",
			"name": "Stunt King",
			"description": "Perform 5 perfect stunts in one run!",
			"reward_coins": 300,
			"reward_xp": 150
		},
		{
			"type": "no_crash",
			"name": "Perfect Run",
			"description": "Complete the level without crashing!",
			"reward_coins": 250,
			"reward_xp": 125
		}
	]
	
	return challenges[randi() % challenges.size()]

func save_adventure_progress():
	var save_data = {
		"daily_missions": daily_missions,
		"adventure_progress": adventure_progress,
		"last_updated": Time.get_unix_time_from_system()
	}
	# Save to file
	pass

func load_adventure_progress():
	# Load from file
	pass