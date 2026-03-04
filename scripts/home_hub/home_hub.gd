extends Control

@onready var activity_grid = $MarginContainer/VBoxContainer/ActivityGrid


func _ready() -> void:
	var modules_file = FileAccess.open("res://assets/data/modules.json", FileAccess.READ)
	var modules = JSON.parse_string(modules_file.get_as_text())
	var activity_card_scene = preload("res://scenes/components/activity_card.tscn")

	for module in modules["modules"]:
		if module["enabled"]:
			var activity_card = activity_card_scene.instantiate()
			activity_grid.add_child(activity_card)
			activity_card.setup(module)
