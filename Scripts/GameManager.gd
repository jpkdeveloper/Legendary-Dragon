extends Node

var cover_rock_prefab = ResourceLoader.load("res://Prefabs/rock_cover.tscn") as PackedScene
var cover_rock_prefab_array: Array = []
var MAX_SIZE_ROCKS = 2

func _ready():
	cover_rock_prefab_array.resize(5)

# Define collision layer names and bitmasks
var layer_names = {
	"Terrain": 0,
	"Bounds": 1,
	"Rock": 2,
	"Player": 3,
	"Enemy": 4,
	"Ability": 5,
}

func get_layer(bitmask: int) -> String:
	for layer_name in layer_names.keys():
		var layer_bitmask = layer_names[layer_name]
		if bitmask & (1 << layer_bitmask) != 0:
			return layer_name
	return ""

# Optional: Method to get bitmask from layer name
func get_bitmask(layer_name: String) -> int:
	return layer_names.get(layer_name, 0)

func clear_cover_rock(cover_rock_prefab):
	if(cover_rock_prefab == cover_rock_prefab_array[0]):
		cover_rock_prefab_array[0] = null
		cover_rock_prefab_array[0] = cover_rock_prefab_array[1]
	elif (cover_rock_prefab == cover_rock_prefab_array[1]):
		cover_rock_prefab_array[1] = null

	cover_rock_prefab.queue_free()


func add_cover_rock():
	var cover_rock = cover_rock_prefab.instantiate()
	get_tree().root.get_child(0).add_child(cover_rock)

	if cover_rock_prefab_array[0] == null:
		cover_rock_prefab_array[0] = cover_rock
	elif cover_rock_prefab_array[1] == null:
		cover_rock_prefab_array[1] = cover_rock_prefab_array[0]
		cover_rock_prefab_array[0] = cover_rock
	else:
		cover_rock_prefab_array[1].destroy_rock()
		cover_rock_prefab_array[1] = cover_rock_prefab_array[0]
		cover_rock_prefab_array[0] = cover_rock

	return cover_rock
