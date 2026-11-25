class_name HitFlash

# Flashes a mesh red and fades it back to normal. Uses a transparent unshaded overlay
# so the creature's own material is untouched; every overlay shares one shader variant.
const COLOR := Color(1.0, 0.1, 0.05, 0.6)

static func flash(mesh: MeshInstance3D, duration: float = 0.5) -> void:
	if mesh == null or not mesh.is_inside_tree():
		return
	var existing = mesh.get_meta("hit_flash_tween", null)
	if existing is Tween and existing.is_valid():
		existing.kill()
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.albedo_color = COLOR
	mesh.material_overlay = mat
	var tween := mesh.create_tween()
	mesh.set_meta("hit_flash_tween", tween)
	tween.tween_property(mat, "albedo_color:a", 0.0, duration)
	tween.tween_callback(func(): mesh.material_overlay = null)
