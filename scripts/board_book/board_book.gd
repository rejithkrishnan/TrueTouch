extends Control

@onready var back_button = $BackButton
@onready var category_page = $CenterContainer/CategoryPage


func _ready() -> void:
	back_button.pressed.connect(_on_back_button_pressed)

	var content_file = FileAccess.open("res://assets/modules/board_book/content.json", FileAccess.READ)
	var content = JSON.parse_string(content_file.get_as_text())
	var category = content["categories"][0]
	var items = category["items"]
	var card_scene = preload("res://scenes/components/card.tscn")

	for item in items:
		var card = card_scene.instantiate()
		category_page.add_child(card)
		card.setup(item)


func _on_back_button_pressed() -> void:
	var scene_manager = get_node("/root/App/SceneManager")
	scene_manager.switch_to("res://scenes/home_hub/home_hub.tscn")
