extends TextureRect

@export var transisition_duration: float = 2

func _ready():
	texture = GameManager.full_screen_texture
	var tween = create_tween() as Tween
	tween.set_trans(Tween.TRANS_LINEAR)
	tween.set_ease(Tween.EASE_IN_OUT)
	modulate = Color(1, 1, 1, 1)

	tween.tween_property(self, "modulate:a", 0, transisition_duration)
