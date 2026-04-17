extends TextureButton

@onready var card_icon = $ShadowFrame/ClippingFrame/CardIcon
@onready var card_label = $CardLabel

var _scene_path: String = ""


func _ready() -> void:
	pivot_offset = size / 2.0
	pressed.connect(_on_card_pressed)
	_start_breathing()


func _start_breathing() -> void:
	# Randomize initial start delay so cards don't breathe in perfect sync
	await get_tree().create_timer(randf_range(0.0, 2.0)).timeout
	_play_next_breath()


func _play_next_breath() -> void:
	if not is_inside_tree():
		return # Safety check if scene changed

	# Generate totally fresh random parameters for THIS specific breath
	var duration = randf_range(1.5, 2.0) # Much slower, subtler breathing
	var max_scale = randf_range(1.01, 1.03) # Barely noticeable scale (101% to 103%)
	var tilt_angle = deg_to_rad(randf_range(-1.0, 1.0)) # Extremely subtle tilt

	var tween = create_tween().set_parallel(true)

	# Outward breath
	tween.tween_property(self, "scale", Vector2(max_scale, max_scale), duration) \
	.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(self, "rotation", tilt_angle, duration) \
	.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	# Inward breath (Back to neutral)
	tween.chain().tween_property(self, "scale", Vector2(1.0, 1.0), duration) \
	.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(self, "rotation", 0.0, duration) \
	.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	# Once this breath is fully done, start the next one with new random values
	tween.chain().tween_callback(_play_next_breath)


func _on_card_pressed() -> void:
	scale = Vector2(1.1, 1.1)
	var tween = create_tween()
	tween.tween_property(self, "scale", Vector2(1.0, 1.0), 0.2)
	await tween.finished

	if App.is_vibration_enabled:
		Input.vibrate_handheld(50)

	var scene_manager = get_node("/root/App/SceneManager")
	scene_manager.switch_to(_scene_path)


func setup(module: Dictionary) -> void:
	_scene_path = module["scene"]
	card_label.text = module["name"]
	if ResourceLoader.exists(module["icon"]):
		card_icon.texture = load(module["icon"])
