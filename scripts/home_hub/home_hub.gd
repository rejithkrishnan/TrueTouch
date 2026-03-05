extends Control

@onready var app_background = $AppBackground
@onready var activity_grid = $MarginContainer/VBoxContainer/ActivityGrid


func _ready() -> void:
	_start_background_animation()

	# Show the visible Parent Corner button on the Home Hub
	var app = get_node("/root/App")
	if app:
		app.set_gate_visible(true)

	var modules_file = FileAccess.open("res://assets/data/modules.json", FileAccess.READ)
	var modules = JSON.parse_string(modules_file.get_as_text())
	var activity_card_scene = preload("res://scenes/components/activity_card.tscn")

	for module in modules["modules"]:
		if module["enabled"]:
			var activity_card = activity_card_scene.instantiate()
			activity_grid.add_child(activity_card)
			activity_card.setup(module)


func _start_background_animation() -> void:
	# Subtle parallax breath for background
	app_background.pivot_offset = get_viewport_rect().size / 2.0
	var tween = create_tween().set_loops().set_parallel(true)

	# Scale breathing
	tween.tween_property(app_background, "scale", Vector2(1.05, 1.05), 10.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.chain().tween_property(app_background, "scale", Vector2(1.0, 1.0), 10.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	# Slight drift
	tween.tween_property(app_background, "position", Vector2(-10, -10), 12.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.chain().tween_property(app_background, "position", Vector2(0, 0), 12.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
