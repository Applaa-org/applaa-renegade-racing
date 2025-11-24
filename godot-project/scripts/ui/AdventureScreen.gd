extends Control
class_name AdventureScreen

@onready var stats_label: Label = $StatsPanel/StatsLabel
@onready var missions_label: Label = $MissionsPanel/MissionsLabel
@onready var achievements_label: Label = $AchievementsPanel/AchievementsLabel
@onready var back_button: Button = $BackButton

var adventure_manager: AdventureManager

func _ready():
	adventure_manager = $AdventureManager
	back_button.pressed.connect(go_back)
	
	# Connect to adventure signals
	adventure_manager.daily_mission_completed.connect(_on_mission_completed)
	adventure_manager.achievement_unlocked.connect(_on_achievement_unlocked)
	adventure_manager.adventure_reward_earned.connect(_on_reward_earned)
	
	update_display()

func update_display():
	update_stats_display()
	update_missions_display()
	update_achievements_display()

func update_stats_display():
	var stats = adventure_manager.get_adventure_stats()
	var stats_text = "Adventure Level: %d\n" % stats.level
	stats_text += "XP: %d/%d\n" % [stats.xp, stats.xp_needed]
	stats_text += "Missions Completed: %d\n" % stats.total_missions_completed
	stats_text += "Achievements: %d/%d" % [stats.unlocked_achievements, stats.total_achievements]
	
	stats_label.text = stats_text

func update_missions_display():
	var missions = adventure_manager.get_mission_progress()
	var missions_text = "Daily Missions:\n\n"
	
	for mission in missions:
		var status = "✓" if mission.completed else "○"
		missions_text += "%s %s (%d/%d)\n" % [
			status, 
			mission.description % mission.target,
			mission.progress,
			mission.target
		]
	
	missions_label.text = missions_text

func update_achievements_display():
	var achievements = adventure_manager.get_achievement_progress()
	var achievements_text = "Achievements:\n\n"
	
	for achievement in achievements:
		var status = "✓" if achievement.unlocked else "○"
		achievements_text += "%s %s\n" % [status, achievement.name]
		achievements_text += "  %s\n" % achievement.description
		achievements_text += "  Reward: %d XP\n\n"
	
	achievements_text = achievements_text

func _on_mission_completed(mission: Dictionary):
	# Show mission completion popup
	show_popup("Mission Complete!", mission.description + "\nReward: %d coins" % mission.reward)
	update_display()

func _on_achievement_unlocked(achievement: Dictionary):
	# Show achievement unlock popup
	show_popup("Achievement Unlocked!", achievement.name + "\n+%d XP" % achievement.xp_reward)
	update_display()

func _on_reward_earned(reward: Dictionary):
	# Show reward popup
	var reward_text = "Level %d Reward!\n" % reward.level
	reward_text += "%d coins\n" % reward.coins
	if reward.unlock:
		reward_text += "Unlocked: %s" % reward.unlock
	
	show_popup("Reward Earned!", reward_text)
	update_display()

func show_popup(title: String, message: String):
	# Create popup notification
	var popup = AcceptDialog.new()
	popup.title = title
	popup.dialog_text = message
	add_child(popup)
	popup.popup_centered()
	
	# Auto-close after 3 seconds
	await get_tree().create_timer(3.0).timeout
	popup.queue_free()

func go_back():
	get_tree().change_scene_to_file("res://scenes/Main.tscn")