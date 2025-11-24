extends Button
class_name LevelButton

signal level_selected(level_index: int)

@onready var level_label: Label = $LevelLabel
@onready var stars_container: HBoxContainer = $StarsContainer
@onready var lock_icon: TextureRect = $LockIcon

var level_index: int
var level_data: TrackResource
var is_unlocked: bool = false

func setup_level(index: int, data: TrackResource):
	level_index = index
	level_data = data
	
	# Setup visual
	level_label.text = str(index + 1)
	
	# Check if unlocked
	is_unlocked = check_unlock_status()
	
	# Update appearance
	update_appearance()

func check_unlock_status() -> bool:
	# First level is always unlocked
	if level_index == 0:
		return true
	
	# Check completion of previous level
	var previous_completed = GameManager.get_level_completion(level_index - 1)
	return previous_completed.completed

func update_appearance():
	if is_unlocked:
		# Show level number
		level_label.visible = true
		lock_icon.visible = false
		disabled = false
		
		# Show stars based on completion
		update_stars()
	else:
		# Show lock
		level_label.visible = false
		lock_icon.visible = true
		disabled = true
		
		# Clear stars
		for child in stars_container.get_children():
			child.queue_free()

func update_stars():
	# Clear existing stars
	for child in stars_container.get_children():
		child.queue_free()
	
	# Get completion data
	var completion = GameManager.get_level_completion(level_index)
	var stars_earned = completion.stars
	
	# Create star icons
	for i in range(3):
		var star = TextureRect.new()
		star.texture = preload("res://assets/ui/star.png")
		star.size = Vector2(20, 20)
		
		if i < stars_earned:
			star.modulate = Color.YELLOW
		else:
			star.modulate = Color.GRAY
		
		stars_container.add_child(star)

func _on_pressed():
	level_selected.emit(level_index)