extends Control

@onready var back_button = $BackButton
@onready var category_container = $CategoryContainer
@onready var page_indicator = $PageIndicator
@onready var app_background = $AppBackground

var _current_page: int = 0
var _total_pages: int = 0

var _drag_start_x: float = 0.0
var _container_start_x: float = 0.0
var _is_dragging: bool = false

const SCREEN_WIDTH: float = 720.0
const SNAP_THRESHOLD: float = 0.2


func _ready() -> void:
	_start_background_animation()
	back_button.pressed.connect(_on_back_button_pressed)

	# Hide the visible Parent Corner button while in the Board Book
	var app = get_node("/root/App")
	if app:
		app.set_gate_visible(false)

	var content_file = FileAccess.open(
		"res://assets/modules/board_book/content.json",
		FileAccess.READ,
	)
	var content = JSON.parse_string(content_file.get_as_text())
	var all_categories = content["categories"]
	var categories = []

	# Load Settings to filter categories
	var config = ConfigFile.new()
	var err = config.load("user://board_book_settings.cfg")

	for category in all_categories:
		var category_id = category["id"]
		var is_enabled = true # Default to true if no settings exist

		if err == OK and config.has_section_key("categories", category_id):
			is_enabled = config.get_value("categories", category_id)

		if is_enabled:
			categories.append(category)

	randomize()
	if categories.size() > 0:
		categories.shuffle() # Shuffle the order of categories (pages)
	else:
		print("Warning: No categories enabled for Board Book!")

	_total_pages = categories.size()
	var card_scene = preload("res://scenes/components/card.tscn")
	var screen_height: float = get_viewport_rect().size.y

	# Calculate maximum square card size that fits two cards and margins vertically
	# vertical_padding = dots (80) + top margin (60) + v_sep (20) + bottom buffer (20)
	var vertical_padding: float = 80.0 + 60.0 + 20.0 + 20.0
	var max_card_height: float = (screen_height - vertical_padding) / 2.0
	var max_card_width: float = SCREEN_WIDTH - 60.0 # minus left/right margins
	var card_dimension: float = min(max_card_width, max_card_height)
	var dynamic_card_size: Vector2 = Vector2(card_dimension, card_dimension)

	for i in range(_total_pages):
		var category = categories[i]
		var items = category["items"]
		items.shuffle() # Shuffle items on this specific page

		var page = Control.new()
		page.name = "Page_" + str(i)
		page.position = Vector2(i * SCREEN_WIDTH, 0)
		page.size = Vector2(SCREEN_WIDTH, screen_height - 80)
		category_container.add_child(page)

		var margin = MarginContainer.new()
		margin.set_anchors_preset(Control.PRESET_FULL_RECT)
		margin.add_theme_constant_override("margin_left", 30)
		margin.add_theme_constant_override("margin_right", 30)
		margin.add_theme_constant_override("margin_top", 60)
		page.add_child(margin)

		var vbox = VBoxContainer.new()
		vbox.alignment = BoxContainer.ALIGNMENT_CENTER
		vbox.add_theme_constant_override("separation", 20)
		margin.add_child(vbox)

		for item in items:
			var card = card_scene.instantiate()
			card.custom_minimum_size = dynamic_card_size
			card.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			vbox.add_child(card)
			card.setup(item)

		var dot = ColorRect.new()
		dot.name = "Dot_" + str(i)
		dot.custom_minimum_size = Vector2(12, 12)
		page_indicator.add_child(dot)

	_update_dots()


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			_drag_start_x = event.position.x
			_container_start_x = category_container.position.x
			_is_dragging = true
		else:
			if _is_dragging:
				_snap_or_bounce()
			_is_dragging = false

	elif event is InputEventScreenDrag and _is_dragging:
		var delta: float = event.position.x - _drag_start_x
		var new_x: float = _container_start_x + delta
		var min_x: float = -((_total_pages - 1) * SCREEN_WIDTH)

		# Elastic edge bounce
		if new_x > 0.0:
			new_x = new_x * 0.3
		elif new_x < min_x:
			new_x = min_x + (new_x - min_x) * 0.3

		category_container.position.x = new_x
		get_viewport().set_input_as_handled()


func _snap_or_bounce() -> void:
	var drag_dist: float = category_container.position.x - _container_start_x
	var threshold: float = SCREEN_WIDTH * SNAP_THRESHOLD

	if drag_dist < -threshold and _current_page < _total_pages - 1:
		_current_page += 1
	elif drag_dist > threshold and _current_page > 0:
		_current_page -= 1

	var target_x: float = -_current_page * SCREEN_WIDTH
	var tween = create_tween()
	tween.tween_property(
		category_container,
		"position:x",
		target_x,
		0.25,
	).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	_update_dots()


func _update_dots() -> void:
	for i in range(_total_pages):
		var dot = page_indicator.get_child(i)
		if i == _current_page:
			dot.modulate = Color(1, 1, 1, 1.0)
		else:
			dot.modulate = Color(1, 1, 1, 0.3)


func _on_back_button_pressed() -> void:
	var scene_manager = get_node("/root/App/SceneManager")
	scene_manager.switch_to("res://scenes/home_hub/home_hub.tscn")


func _start_background_animation() -> void:
	# Subtle parallax breath for background
	app_background.pivot_offset = get_viewport_rect().size / 2.0
	var tween = create_tween().set_loops().set_parallel(true)

	# Scale breathing
	tween.tween_property(app_background, "scale", Vector2(1.05, 1.05), 8.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.chain().tween_property(app_background, "scale", Vector2(1.0, 1.0), 8.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	# Slight drift
	tween.tween_property(app_background, "position", Vector2(-15, -15), 11.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.chain().tween_property(app_background, "position", Vector2(0, 0), 11.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
