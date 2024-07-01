extends ProgressBar
class_name DragonHP

@export var fadeDelay: float = 3
@export var fadeInDuration: float = 2

# Called when the node enters the scene tree for the first time.
func _ready():
	modulate.a = 0
	await get_tree().create_timer(fadeDelay).timeout
	_blend_in()

func set_max_hp(amount: float):
	max_value = amount

func set_hp_amount(amount: float):
	print(amount)
	value = amount

func _blend_in():
	var tween1 = create_tween()
	tween1.set_trans(Tween.TRANS_LINEAR)
	tween1.set_ease(Tween.EASE_IN_OUT)
	tween1.tween_property(self, "modulate:a", 1, fadeInDuration)
