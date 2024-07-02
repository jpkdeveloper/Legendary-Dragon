extends MeshInstance3D
class_name WinText

@export var fadeInDuration: float = 2
var shader_material: ShaderMaterial
var target_color: Color
var original_color: Color

var _current_color: Color
var current_color: Color:
	get:
		return _current_color
	set(value):
		shader_material.set_shader_parameter("Color", value)
		_current_color = value

# Called when the node enters the scene tree for the first time.
func _ready():
	var meshMaterial = mesh.surface_get_material(0) as Material
	shader_material = meshMaterial as ShaderMaterial
	target_color = shader_material.get_shader_parameter("Color") as Color
	original_color = target_color
	var hidden_color = target_color as Color
	hidden_color.a = 0
	current_color = hidden_color

func _blend_in():
	var tween1 = create_tween()
	tween1.set_trans(Tween.TRANS_LINEAR)
	tween1.set_ease(Tween.EASE_IN_OUT)
	tween1.tween_property(self, "current_color", target_color, fadeInDuration)
