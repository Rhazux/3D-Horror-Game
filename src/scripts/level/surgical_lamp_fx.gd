class_name SurgicalLampFx
extends RefCounted
## Sdílený svítivý materiál operační lampy (lze rozsvítit událostí).

static var _mat: StandardMaterial3D


static func glass_mat() -> StandardMaterial3D:
	if _mat == null:
		_mat = Mats.emissive_unique(Color(1.0, 0.97, 0.9), 0.0)
	return _mat


static func set_energy(e: float) -> void:
	glass_mat().emission_energy_multiplier = e
