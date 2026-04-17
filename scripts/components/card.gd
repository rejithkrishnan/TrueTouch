extends TextureButton

@onready var main_frame = $ShadowFrame
@onready var card_image = $ShadowFrame/ClippingFrame/CardImage
@onready var card_video = $ShadowFrame/ClippingFrame/CardVideo
@onready var reward_particles = $RewardParticles
@onready var sound_player = $SoundPlayer
@onready var card_label = $ShadowFrame/CardLabel

var _voice_path: String = ""
var _sound_path: String = ""
var _video_path: String = ""
var _label: String = ""
var _touch_start_position: Vector2 = Vector2.ZERO

static var _is_any_playing: bool = false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_PASS
	pivot_offset = size / 2.0
	reward_particles.emitting = false
	reward_particles.z_as_relative = false
	reward_particles.z_index = 100


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			_touch_start_position = event.position
		else:
			var delta: float = event.position.distance_to(_touch_start_position)
			print("	delta: ", delta)
			if delta == 0:
				reward_particles.position = _touch_start_position
				reward_particles.one_shot = false
				reward_particles.restart()
				_on_card_pressed()
			reward_particles.emitting = false


func _on_card_pressed() -> void:
	if _is_any_playing:
		return

	_is_any_playing = true

	scale = Vector2(1.1, 1.1)
	var tween = create_tween()
	tween.tween_property(self, "scale", Vector2(1.0, 1.0), 0.3)

	if App.is_vibration_enabled:
		Input.vibrate_handheld(50)

	if ResourceLoader.exists(_video_path):
		card_image.hide()
		card_video.show()
		card_video.play()

	if App.is_sound_enabled and not sound_player.playing:
		if ResourceLoader.exists(_voice_path):
			sound_player.stream = load(_voice_path)
			sound_player.play()
			await sound_player.finished
			await get_tree().create_timer(0.5).timeout
			sound_player.play()
			await sound_player.finished

		# await get_tree().create_timer(0.5).timeout

		if ResourceLoader.exists(_sound_path):
			sound_player.stream = load(_sound_path)
			sound_player.play()
			await sound_player.finished

	if ResourceLoader.exists(_video_path):
		if card_video.is_playing():
			await card_video.finished
		card_video.hide()
		card_image.show()

	_is_any_playing = false


func setup(item: Dictionary) -> void:
	_voice_path = item["voice"]
	_sound_path = item["sound"]
	_video_path = item.get("video", "")
	_label = item["label"]
	card_label.text = item["label"]

	# Apply a random soft nursery color to the text
	var colors = [
		Color(1, 0.45, 0.45), # Soft Coral
		Color(0.45, 0.85, 0.6), # Soft Mint
		Color(0.45, 0.65, 1.0), # Soft Sky
		Color(0.75, 0.55, 0.9), # Soft Lavender
		Color(1.0, 0.8, 0.3), # Soft Sunbeam
		Color(1.0, 0.6, 0.4), # Soft Peach
	]
	card_label.add_theme_color_override("font_color", colors.pick_random())

	if ResourceLoader.exists(item["image"]):
		card_image.texture = load(item["image"])
		_start_alive_animation()

	if ResourceLoader.exists(_video_path):
		card_video.stream = load(_video_path)
		card_video.hide()


func _start_alive_animation() -> void:
	# Center the pivot so rotation happens from the card center
	main_frame.pivot_offset = main_frame.size / 2.0
	_drift_and_sway()


func _drift_and_sway() -> void:
	# 1. Random Drift (Translation)
	var max_drift = 12.0
	var target_pos = Vector2(
		randf_range(-max_drift, max_drift),
		randf_range(-max_drift, max_drift),
	)

	# 2. Random Sway (Rotation) - very subtle
	var max_sway = 2.5 # degrees
	var target_rot = deg_to_rad(randf_range(-max_sway, max_sway))

	# 3. Random duration for organic feel
	var duration = randf_range(3.5, 6.0)

	var tween = create_tween().set_parallel(true)
	tween.tween_property(main_frame, "position", target_pos, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(main_frame, "rotation", target_rot, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	# Loop when finished
	tween.chain().finished.connect(_drift_and_sway)
