extends TextureButton

@onready var card_image = $CardImage
@onready var reward_particles = $RewardParticles
@onready var sound_player = $SoundPlayer

var _voice_path: String = ""
var _sound_path: String = ""
var _label: String = ""

var _can_be_pressed: bool = true


func _ready() -> void:
	pivot_offset = size / 2.0
	reward_particles.emitting = false
	pressed.connect(_on_card_pressed)


func _on_card_pressed() -> void:
	if not _can_be_pressed:
		return

	_can_be_pressed = false
	get_tree().create_timer(1.5).timeout.connect(func(): _can_be_pressed = true)

	scale = Vector2(1.1, 1.1)
	var tween = create_tween()
	tween.tween_property(self, "scale", Vector2(1.0, 1.0), 0.2)

	Input.vibrate_handheld(50)

	#Play voice to be done later

	reward_particles.restart()

	await get_tree().create_timer(0.5).timeout
	sound_player.play()


func setup(item: Dictionary) -> void:
	_voice_path = item["voice"]
	_sound_path = item["sound"]
	_label = item["label"]
	if ResourceLoader.exists(item["image"]):
		card_image.texture = load(item["image"])
	if ResourceLoader.exists(_sound_path):
		sound_player.stream = load(_sound_path)
