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
