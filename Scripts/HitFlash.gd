class_name HitFlash

# Flashes a mesh red and fades back to normal by tweening the albedo colour of its own
# material. This only changes a uniform value, so it never builds a new shader (a new
# overlay material did, and stalled the web build on every hit).
const FLASH_COLOR := Color(2.5, 0.25, 0.2, 1.0)

# Give this mesh its own copy of the material (same shader, shared compile) so flashing
# one creature doesn't tint all of them. Call once, when the creature is created.
static func prepare(mesh: MeshInstance3D) -> void:
	if mesh == null or mesh.has_meta("hit_flash_mat"):
		return
	var base := mesh.get_active_material(0) as StandardMaterial3D
	if base == null:
		return
	var mat := base.duplicate() as StandardMaterial3D
	mesh.set_surface_override_material(0, mat)
	mesh.set_meta("hit_flash_mat", mat)
	mesh.set_meta("hit_flash_color", base.albedo_color)

static func flash(mesh: MeshInstance3D, duration: float = 0.5) -> void:
	if mesh == null or not mesh.is_inside_tree():
		return
	prepare(mesh)
	var mat := mesh.get_meta("hit_flash_mat", null) as StandardMaterial3D
	if mat == null:
		return
	var existing = mesh.get_meta("hit_flash_tween", null)
	if existing is Tween and existing.is_valid():
		existing.kill()
	var normal: Color = mesh.get_meta("hit_flash_color")
	mat.albedo_color = FLASH_COLOR
	var tween := mesh.create_tween()
	mesh.set_meta("hit_flash_tween", tween)
	tween.tween_property(mat, "albedo_color", normal, duration)
