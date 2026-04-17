extends Node2D

class_name App

static var is_sound_enabled: bool = true
static var is_vibration_enabled: bool = true
static var is_music_enabled: bool = true

@onready var scene_manager: Node = $SceneManager
@onready var gate_trigger: Control = %ParentalGateTrigger
@onready var progress_marker: Control = %ProgressMarker
@onready var gate_label: Label = %GateLabel
@onready var parent_menu_scene: PackedScene = load("res://scenes/parent_menu.tscn")

@onready var bg_music_player: AudioStreamPlayer = $BackgroundMusicPlayer

var _hold_time: float = 0.0
var _is_holding: bool = false
const HOLD_DURATION: float = 3.0

const SETTINGS_PATH: String = "user://settings.cfg"


func _ready() -> void:
	# Disable the default Android back gesture quitting the app entirely
	get_tree().set_quit_on_go_back(false)

	# scene_manager.switch_to("res://scenes/splash/splash.tscn")
	scene_manager.switch_to("res://scenes/home_hub/home_hub.tscn")
	gate_trigger.gui_input.connect(_on_gate_gui_input)
	progress_marker.visible = false

	# Default state: Gate is "hidden" (semi-transparent) until explicitly enabled
	set_gate_visible(false)

	App.load_settings()

	if is_music_enabled and not bg_music_player.playing and bg_music_player.stream:
		bg_music_player.play()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		# Disable the Android back button so the toddler cannot exit the app accidentally.
		# They must use the Parent Menu (long-press top right) to exit.
		pass


func _process(delta: float) -> void:
	if _is_holding:
		_hold_time += delta
		var percent: float = _hold_time / HOLD_DURATION

		# Show visual feedback
		progress_marker.visible = true
		# Scale the width of the progress marker (ColorRect) to show progress
		progress_marker.size.x = gate_trigger.size.x * percent

		if _hold_time >= HOLD_DURATION:
			_is_holding = false
			_hold_time = 0.0
			progress_marker.visible = false
			_on_gate_success()


func _on_gate_gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			_is_holding = true
		else:
			_is_holding = false
			_hold_time = 0.0
			progress_marker.visible = false


func _on_gate_success() -> void:
	var menu = parent_menu_scene.instantiate()
	add_child(menu)


func set_gate_visible(p_visible: bool) -> void:
	# When visible, it's a clear button. When hidden, it's a subtle ghost trigger (10% opacity).
	if p_visible:
		gate_trigger.modulate.a = 1.0
		gate_trigger.mouse_filter = Control.MOUSE_FILTER_STOP
	else:
		gate_trigger.modulate.a = 0.1
		gate_trigger.mouse_filter = Control.MOUSE_FILTER_STOP


static func save_settings() -> void:
	var config = ConfigFile.new()
	config.load(SETTINGS_PATH)
	config.set_value("settings", "is_sound_enabled", is_sound_enabled)
	config.set_value("settings", "is_vibration_enabled", is_vibration_enabled)
	config.set_value("settings", "is_music_enabled", is_music_enabled)
	config.save(SETTINGS_PATH)


static func load_settings() -> void:
	var config = ConfigFile.new()
	var err = config.load(SETTINGS_PATH)
	if err == OK:
		is_sound_enabled = config.get_value("settings", "is_sound_enabled", true)
		is_vibration_enabled = config.get_value("settings", "is_vibration_enabled", true)
		is_music_enabled = config.get_value("settings", "is_music_enabled", true)
