extends Node3D
class_name PlayerHealth

@export var healthMesh: Array[MeshInstance3D]
@export var fullHeart: StandardMaterial3D
@export var emptyHeart: StandardMaterial3D
@export var fadeDelay: float = 3
@export var fadeInDuration: float = 2
var amountHealth = 5


# Called when the node enters the scene tree for the first time.
func _ready():
	fullHeart.albedo_color.a = 0
	emptyHeart.albedo_color.a = 0

	if(healthMesh.size() != 5):
		print("playerHealthUI is not set correctly")
	change_health(5)
	add_to_group("game_start")

func on_game_start():
	await get_tree().create_timer(fadeDelay).timeout
	_blend_in()

func change_health(amount: int):
	if(amount > 5):
		amount = 5
	elif(amount < 0):
		amount = 0

	for i in range(healthMesh.size()):
		if(amount <= i):
			healthMesh[i].material_override = emptyHeart
		else:
			healthMesh[i].material_override = fullHeart

func _blend_in():
	var tween1 = create_tween()
	tween1.set_trans(Tween.TRANS_LINEAR)
	tween1.set_ease(Tween.EASE_IN_OUT)
	tween1.tween_property(fullHeart, "albedo_color:a", 1, fadeInDuration)

	var tween2 = create_tween()
	tween2.set_trans(Tween.TRANS_LINEAR)
	tween2.set_ease(Tween.EASE_IN_OUT)
	tween2.tween_property(emptyHeart, "albedo_color:a", 1, fadeInDuration)

func _blend_out():
	var tween1 = create_tween()
	tween1.set_trans(Tween.TRANS_LINEAR)
	tween1.set_ease(Tween.EASE_IN_OUT)
	tween1.tween_property(fullHeart, "albedo_color:a", 0, fadeInDuration)

	var tween2 = create_tween()
	tween2.set_trans(Tween.TRANS_LINEAR)
	tween2.set_ease(Tween.EASE_IN_OUT)
	tween2.tween_property(emptyHeart, "albedo_color:a", 0, fadeInDuration)
