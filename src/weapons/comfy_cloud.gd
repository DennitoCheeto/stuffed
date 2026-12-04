class_name ComfyCloud
extends StuffingCloud
## Evolved Stuffing Cloud (+ Extra Stuffing, spec 11 §4.3/4.3b): a bigger, harder cloud with its own
## aura look (`aura`: turning seam, circling tufts, a breath) that sends out a comfy wave every few
## seconds, and a trail of fluff puffs while its hero walks (`trail`). The puffs hurt on the
## cloud's beat, and every zombie the cloud, a puff or a wave pops mends the cloud's own hero.

var trail: FluffTrail
var aura: CloudAura


func _ready() -> void:
	trail = FluffTrail.new()
	trail.weapon = self
	add_child(trail)
	aura = CloudAura.new()
	aura.weapon = self
	add_child(aura)


func attack() -> bool:
	var puffed: bool = super()
	if puffed:
		trail.hurt_all()
	return puffed


func _cloud_kind() -> GDScript:
	return ComfyAuraProjectile
