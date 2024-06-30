extends MeshInstance3D
class_name Winds

@export var wind_color_change_duration: float = 1
@export var target_color: Color
var default_wind_color_value: Color
var wind_tween: Tween
var wind_Material: ShaderMaterial

var isIncreasing: bool = false
var _current_wind_color: Color
var current_wind_color: Color:
	get:
		return _current_wind_color
	set(value):
		var custom_color = value
		wind_Material.set_shader_parameter("Color", custom_color)
		_current_wind_color = value

# Called when the node enters the scene tree for the first time.
func _ready():
	if get_surface_override_material(0) != null:
		var material = get_surface_override_material(0) as Material
		wind_Material = material as ShaderMaterial
		default_wind_color_value = wind_Material.get_shader_parameter("Color")
		current_wind_color = default_wind_color_value

	else:
		print("No next pass material found.")

func animate_wind_toggle():
	isIncreasing = !isIncreasing

	if(wind_tween != null):
		wind_tween.kill()
	wind_tween = create_tween()
	wind_tween.set_trans(Tween.TRANS_LINEAR)
	wind_tween.set_ease(Tween.EASE_IN_OUT)
	var custom_color: Color
	var new_target_color: Color

	if(isIncreasing):
		new_target_color = target_color
	else:
		new_target_color = default_wind_color_value

	wind_tween.tween_property(self, "current_wind_color", new_target_color, wind_color_change_duration)
