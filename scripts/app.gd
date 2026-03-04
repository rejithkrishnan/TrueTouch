extends Node2D

@onready var scene_manager: Node = $SceneManager

func _ready() -> void:
	scene_manager.switch_to("res://scenes/home_hub/home_hub.tscn")
