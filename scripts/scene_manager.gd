extends Node

var _current_scene: Node = null


func switch_to(scene_path: String) -> void:
	if _current_scene:
		_current_scene.queue_free()
	_current_scene = null
	var new_scene: PackedScene = load(scene_path)
	_current_scene = new_scene.instantiate()
	add_child(_current_scene)
