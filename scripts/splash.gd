extends Control

@onready var texture_rect: TextureRect = $TextureRect

func _ready() -> void:
	# Wait and Transition (No fade-in, as requested)
	await get_tree().create_timer(3.0).timeout
	var app = get_node("/root/App")
	if app:
		app.scene_manager.switch_to("res://scenes/home_hub/home_hub.tscn")
