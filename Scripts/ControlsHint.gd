extends Label
# On-screen control reminder that fades in when the game starts, like the health bars.

@export var fadeDelay: float = 3
@export var fadeInDuration: float = 3

func _ready():
	modulate.a = 0
	add_to_group("game_start")

func on_game_start():
	await get_tree().create_timer(fadeDelay).timeout
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_LINEAR)
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(self, "modulate:a", 1.0, fadeInDuration)
