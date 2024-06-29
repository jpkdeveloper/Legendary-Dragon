extends MeshInstance3D
class_name Arena

@export var crack_duration: float = 1
var crack_tween: Tween
var crack_Material: ShaderMaterial

var crack_tween_increasing: bool = false
var _current_crack_alpha: float
var current_crack_alpha: float:
	get:
		return _current_crack_alpha
	set(value):
		var custom_color = Color(0.0, 0.0, 0.0, value)
		crack_Material.set_shader_parameter("Color", custom_color)
		_current_crack_alpha = value

		if(_current_crack_alpha >= 1):
			animate_crack_alpha(false)

# Called when the node enters the scene tree for the first time.
func _ready():
	if get_surface_override_material(0) != null:
		var material = get_surface_override_material(0) as Material
		var next_material = material.get_next_pass()
		crack_Material = next_material as ShaderMaterial
	else:
		print("No next pass material found.")

func animate_crack_alpha(isIncreasing: bool):
	if(crack_tween != null):
		crack_tween.kill()
	crack_tween = create_tween()
	crack_tween.set_trans(Tween.TRANS_LINEAR)
	crack_tween.set_ease(Tween.EASE_IN_OUT)
	var custom_color: Color
	var target_alpha: float

	if(isIncreasing):
		crack_tween_increasing = true
		custom_color = Color(0.0, 0.0, 0.0, 0.0)
		crack_Material.set_shader_parameter("Color", custom_color)
		target_alpha = 1
	else:
		crack_tween_increasing = false
		custom_color = Color(0.0, 0.0, 0.0, 1.0)
		crack_Material.set_shader_parameter("Color", custom_color)
		target_alpha = 0

	crack_tween.tween_property(self, "current_crack_alpha", target_alpha, crack_duration / 2)
