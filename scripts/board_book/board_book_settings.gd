extends CanvasLayer

@onready var categories_container: GridContainer = $PanelContainer/MarginContainer/VBoxContainer/CategoriesContainer
@onready var close_btn: Button = $PanelContainer/MarginContainer/VBoxContainer/CloseButton

var content_path: String = "res://assets/modules/board_book/content.json"
var settings_path: String = "user://board_book_settings.cfg"

# Dictionary to store the enabled state of categories: { "animals": true, "vehicles": false }
var category_settings: Dictionary = { }


func _ready() -> void:
	close_btn.pressed.connect(_on_close_button_pressed)
	_load_settings()
	_populate_categories()


func _load_settings() -> void:
	var config = ConfigFile.new()
	var err = config.load(settings_path)

	if err == OK:
		# Load existing settings if they exist
		if config.has_section("categories"):
			for key in config.get_section_keys("categories"):
				category_settings[key] = config.get_value("categories", key)


func _save_settings() -> void:
	var config = ConfigFile.new()
	for category in category_settings.keys():
		config.set_value("categories", category, category_settings[category])
	config.save(settings_path)


func _populate_categories() -> void:
	var file = FileAccess.open(content_path, FileAccess.READ)
	var json_text = file.get_as_text()
	var parsed_data = JSON.parse_string(json_text)

	for category in parsed_data["categories"]:
		var category_id = category["id"]
		var category_name = category["name"]

		# If this is our first time playing, enable all categories by default
		if not category_settings.has(category_id):
			category_settings[category_id] = true

		var checkbox = CheckBox.new()
		checkbox.text = category_name
		checkbox.button_pressed = category_settings[category_id]

		# === NEW STYLING ===
		# 1. Make the text Dark/Black for readability
		checkbox.add_theme_color_override("font_color", Color.BLACK)
		checkbox.add_theme_color_override("font_pressed_color", Color.BLACK)
		checkbox.add_theme_color_override("font_hover_color", Color(0.2, 0.2, 0.2))
		checkbox.add_theme_color_override("font_focus_color", Color.BLACK)

		# 2. Make the checkbox expand to fill the grid column evenly
		checkbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		# ===================

		# Using bind() to pass the category_id, and CheckBox's toggled signal automatically passes the new boolean state
		checkbox.toggled.connect(_on_category_toggled.bind(category_id))

		categories_container.add_child(checkbox)

	# Save the defaults just in case this is the first run
	_save_settings()


func _on_category_toggled(is_pressed: bool, category_id: String) -> void:
	category_settings[category_id] = is_pressed
	_save_settings()


func _on_close_button_pressed() -> void:
	queue_free()
