extends Node

@export var _target_reticle_prefab: PackedScene
@export var _shock_wave_prefab: PackedScene
@export var _hit_particles_prefab: PackedScene

func request_target_reticle(pos: Vector3, time: float):
	var target_reticle = _target_reticle_prefab.instantiate() as TargetReticle
	get_tree().root.get_child(0).add_child(target_reticle)
	target_reticle.init(pos, time)

func request_shock_wave(pos: Vector3, size: float):
	var _shock_wave = _shock_wave_prefab.instantiate() as ShockWave
	get_tree().root.get_child(0).add_child(_shock_wave)
	_shock_wave.init(pos, size)

func request_hit_particles(pos: Vector3):
	var _hit_particles = _hit_particles_prefab.instantiate() as HitParticles
	get_tree().root.get_child(0).add_child(_hit_particles)
	_hit_particles.init(pos)
