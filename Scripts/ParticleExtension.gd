extends Node

func request_target_reticle(pos: Vector3, time: float):
	ParticleManager.request_target_reticle(pos, time)

func request_shock_wave(nodePos: NodePath, size: float):
	var pos = get_node(nodePos).global_transform.origin
	ParticleManager.request_shock_wave(pos, size)
