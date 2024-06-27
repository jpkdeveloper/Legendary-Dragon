#Autoloaded
extends Node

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

