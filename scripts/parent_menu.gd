extends CanvasLayer

@onready var sound_btn: Button = %SoundToggle
@onready var vib_btn: Button = %VibrationToggle
@onready var music_btn: Button = %MusicToggle
@onready var exit_btn: Button = %ExitButton
@onready var close_btn: Button = %CloseButton


func _ready() -> void:
	_update_ui()

	# Connect signals
	sound_btn.pressed.connect(_on_sound_btn_pressed)
	vib_btn.pressed.connect(_on_vib_btn_pressed)
	music_btn.pressed.connect(_on_music_btn_pressed)
	exit_btn.pressed.connect(_on_exit_button_pressed)
	close_btn.pressed.connect(_on_close_button_pressed)

	_setup_dynamic_module_settings()


func _update_ui() -> void:
	var app = get_node("/root/App")
	if not app:
		return

	if app.is_sound_enabled:
		sound_btn.text = "Sound: ON"
		sound_btn.modulate = Color.GREEN
	else:
		sound_btn.text = "Sound: OFF"
		sound_btn.modulate = Color.RED

	if app.is_vibration_enabled:
		vib_btn.text = "Vibration: ON"
		vib_btn.modulate = Color.GREEN
	else:
		vib_btn.text = "Vibration: OFF"
		vib_btn.modulate = Color.RED

	if app.is_music_enabled:
		music_btn.text = "Music: ON"
		music_btn.modulate = Color.GREEN
	else:
		music_btn.text = "Music: OFF"
		music_btn.modulate = Color.RED


func _on_sound_btn_pressed() -> void:
	var app = get_node("/root/App")
	if app:
		app.is_sound_enabled = !app.is_sound_enabled
		_update_ui()
		app.save_settings()


func _on_vib_btn_pressed() -> void:
	var app = get_node("/root/App")
	if app:
		app.is_vibration_enabled = !app.is_vibration_enabled
		_update_ui()
		app.save_settings()


func _on_music_btn_pressed() -> void:
	var app = get_node("/root/App")
	if app:
		app.is_music_enabled = !app.is_music_enabled
		_update_ui()
		app.save_settings()
		if app.bg_music_player:
			if app.is_music_enabled:
				app.bg_music_player.play()
			else:
				app.bg_music_player.stop()


func _on_exit_button_pressed() -> void:
	get_tree().quit()


func _on_close_button_pressed() -> void:
	queue_free()


func _setup_dynamic_module_settings() -> void:
	# 1. Grab the container where all our buttons live
	var container: VBoxContainer = $PanelContainer/MarginContainer/VBoxContainer

	# 2. Add another separator so the module settings stand out from the global app settings
	var separator = HSeparator.new()
	container.add_child(separator)
	# Move the separator so it is right above the 'About' label
	container.move_child(separator, container.get_child_count() - 4)

	# 3. Read our modules.json
	var file = FileAccess.open("res://assets/data/modules.json", FileAccess.READ)
	var json_text = file.get_as_text()
	var parsed_data = JSON.parse_string(json_text)

	# 4. Generate buttons!
	for module in parsed_data["modules"]:
		# We only generate a settings button if the module is turned on and has an ID
		if module.get("enabled", false) and module.has("id"):
			var mod_btn = Button.new()
			# E.g. "Board Book Settings"
			mod_btn.text = module["name"] + " Settings"
			mod_btn.custom_minimum_size = Vector2(240, 60)

			# Connect the button click to a new function, passing the module info
			mod_btn.pressed.connect(func(): _on_module_settings_pressed(module))

			# Add the button to the layout!
			container.add_child(mod_btn)

			# Let's insert the buttons nicely above that new separator we created
			container.move_child(mod_btn, container.get_child_count() - 4)


func _on_module_settings_pressed(module_data: Dictionary) -> void:
	if module_data.has("id") and module_data["id"] == "board_book":
		var settings_scene := load("res://scenes/board_book/board_book_settings.tscn")
		if settings_scene:
			var settings_instance = settings_scene.instantiate()
			var app = get_node("/root/App")
			if app:
				app.add_child(settings_instance)
			else:
				# Fallback just in case
				add_child(settings_instance)
	else:
		print("Settings for ", module_data["name"], " are not implemented yet.")
