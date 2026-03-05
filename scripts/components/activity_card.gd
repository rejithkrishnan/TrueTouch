extends TextureButton

@onready var card_icon = $ShadowFrame/ClippingFrame/CardIcon
@onready var card_label = $CardLabel

var _scene_path: String = ""


func _ready() -> void:
	pivot_offset = size / 2.0
	pressed.connect(_on_card_pressed)
	_start_breathing()


func _start_breathing() -> void:
	# Create a continuous loop: Scale up slightly, then back down
	var tween = create_tween().set_loops()
	tween.tween_property(self, "scale", Vector2(1.04, 1.04), 2.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(self, "scale", Vector2(1.0, 1.0), 2.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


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
