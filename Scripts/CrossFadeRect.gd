extends TextureRect

@export var transisition_duration: float = 2

# Runs every time the scene enters the tree. The game scene is pre-built during loading
# (when there is no intro screenshot yet), so only fade once a screenshot exists.
func _enter_tree():
	if GameManager.full_screen_texture == null:
		return
	texture = GameManager.full_screen_texture
	var tween = create_tween() as Tween
	tween.set_trans(Tween.TRANS_LINEAR)
	tween.set_ease(Tween.EASE_IN_OUT)
	modulate = Color(1, 1, 1, 1)

	tween.tween_property(self, "modulate:a", 0, transisition_duration)
