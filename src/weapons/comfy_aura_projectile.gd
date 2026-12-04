class_name ComfyAuraProjectile
extends CloudProjectile
## The evolved Comfy Cloud's body (spec 11 §4.3b): a soft cream aura instead of the base cloud,
## breathing with its weapon's `CloudAura` (which draws the seam, the tufts and the wave on top).


func _part() -> StringName:
	return ProjectileLook.COMFY_AURA


func _breath() -> float:
	if weapon == null:
		return 1.0
	var aura: CloudAura = weapon.get_node_or_null(NodePath(CloudAura.NAME)) as CloudAura
	return aura.breath() if aura != null else 1.0
