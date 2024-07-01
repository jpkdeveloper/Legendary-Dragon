extends MeshInstance3D


# Called when the node enters the scene tree for the first time.
func _ready():
	await get_tree().create_timer(6.0).timeout
	var tween1 = create_tween()
	tween1.set_trans(Tween.TRANS_LINEAR)
	tween1.set_ease(Tween.EASE_IN_OUT)
	var material = mesh.surface_get_material(0) as StandardMaterial3D
	tween1.tween_property(material, "albedo_color:a", 0, 3)
	await get_tree().create_timer(4.0).timeout
	queue_free()
