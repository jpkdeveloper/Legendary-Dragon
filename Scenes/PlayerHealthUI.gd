extends Node3D
class_name PlayerHealth

@export var healthMesh: Array[MeshInstance3D]
@export var fullHeart: StandardMaterial3D
@export var emptyHeart: StandardMaterial3D
var amountHealth = 5

# Called when the node enters the scene tree for the first time.
func _ready():
	if(healthMesh.size() != 5):
		print("playerHealthUI is not set correctly")
	change_health(5)

func change_health(amount: int):
	if(amount > 5):
		amount = 5
	elif(amount < 0):
		amount = 0

	for i in range(healthMesh.size()):
		if(amount <= i):
			healthMesh[i].set_surface_override_material(0, fullHeart)
		else:
			healthMesh[i].set_surface_override_material(0, emptyHeart)
