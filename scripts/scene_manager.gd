extends Node

@onready var fade_rect: ColorRect = get_node("../FadeLayer/FadeRect")

var _current_scene: Node = null
var _is_transitioning: bool = false


func switch_to(scene_path: String) -> void:
	if _is_transitioning:
		return

	_is_transitioning = true

	# 1. Fade Out (Only if we have a current scene to fade from)
	if _current_scene:
		fade_rect.mouse_filter = Control.MOUSE_FILTER_STOP
		var tween = create_tween()
		tween.tween_property(fade_rect, "color:a", 1.0, 0.3).set_trans(Tween.TRANS_SINE)
		await tween.finished

	# 2. Swap Scene
	if _current_scene:
		_current_scene.queue_free()

	var new_scene_resource: PackedScene = load(scene_path)
	_current_scene = new_scene_resource.instantiate()
	add_child(_current_scene)

	# Small delay to ensure scene is ready
	await get_tree().process_frame

	# 3. Fade In (Only if we faded out)
	if fade_rect.color.a > 0.0:
		var tween = create_tween()
		tween.tween_property(fade_rect, "color:a", 0.0, 0.3).set_trans(Tween.TRANS_SINE)
		await tween.finished

	fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_is_transitioning = false
