extends Camera3D
class_name MainCamera
var rng = RandomNumberGenerator.new()

@export var shake_magnitude = 0.1
@export var shake_dampening = 0.0

var shake_range = 0
var originalPos: Vector3

func _ready():
	originalPos = global_position

# Called when the node enters the scene tree for the first time.
func shake_camera():
	shake_range = 1

func _process(delta):
	if(shake_range > 0):
		shake_range = lerpf(shake_range, 0, shake_dampening * delta)
		var offset = _get_shake_offset()
		global_position = originalPos + offset


func _get_shake_offset() -> Vector3:
	return Vector3(
		rng.randf_range(-shake_range, shake_range),
		rng.randf_range(-shake_range, shake_range),
		rng.randf_range(-shake_range, shake_range)) * shake_magnitude
