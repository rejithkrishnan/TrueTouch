extends Control

@onready var back_button = $BackButton
@onready var app_background = $AppBackground
@onready var speaker_button = $MainLayout/VBoxContainer/SpeakerButton

var all_items: Array = []
var current_target_item: Dictionary = { }


func _ready() -> void:
	# 1. Connect the back button to return to the Home Hub
	back_button.pressed.connect(_on_back_pressed)

	# 2. Start the subtle background drift effect
	_start_background_drift()

	# 3. Start the speaker breathing animation
	_start_speaker_breathing()

	# 4. Load the game data
	_load_data()


func _on_back_pressed() -> void:
	# Use the global SceneManager to fade back to the Home Hub
	var scene_manager = get_node("/root/App/SceneManager")
	scene_manager.switch_to("res://scenes/home_hub/home_hub.tscn")


func _start_background_drift() -> void:
	# Very slow, subtle Ken Burns breathing effect for the background
	app_background.pivot_offset = app_background.size / 2.0
	var tween = create_tween().set_loops()
	tween.tween_property(app_background, "scale", Vector2(1.05, 1.05), 10.0) \
	.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(app_background, "scale", Vector2(1.0, 1.0), 10.0) \
	.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _start_speaker_breathing() -> void:
	# Set pivot to the center based on its custom minimum size (200x200)
	speaker_button.pivot_offset = speaker_button.custom_minimum_size / 2.0

	# Create a rhythmic pulse to invite interaction
	var tween = create_tween().set_loops()
	tween.tween_property(speaker_button, "scale", Vector2(1.08, 1.08), 1.2) \
	.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(speaker_button, "scale", Vector2(1.0, 1.0), 1.2) \
	.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _load_data() -> void:
	# 1. Open the JSON file
	var file = FileAccess.open("res://assets/modules/sound_match/content.json", FileAccess.READ)
	var json_text = file.get_as_text()
	var parsed_data = JSON.parse_string(json_text)

	# 2. Flatten all items from all categories into one big array
	for category in parsed_data["categories"]:
		for item in category["items"]:
			all_items.append(item)

	# 3. Print how many items we loaded to the console to check!
	print("Loaded ", all_items.size(), " items for Sound Match!")

	# 4. Generate the very first puzzle!
	_generate_new_puzzle()


func _generate_new_puzzle() -> void:
	pass
