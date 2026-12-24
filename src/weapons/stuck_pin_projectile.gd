class_name StuckPinProjectile
extends Projectile
## A Pincushion Volley pin left sticking in a zombie it hit, for a moment (spec 11 §4.7). It moves
## with the zombie while that one lives. Only a look, it hurts nothing. A pooled sprite on the
## own-shots layer, under the zombies, so its long end and plum head stick out.

## Its last share of time it fades out.
const FADE_SHARE: float = 0.4

## Seconds since it stuck.
var age: float = 0.0

var _seconds: float = 0.4
var _zombie: Zombie


func _init() -> void:
	ProjectileLook.apply(self, ProjectileLook.VOLLEY_PIN)


func layer() -> Layer:
	return Layer.MARKS


func reset() -> void:
	super()
	age = 0.0
	_zombie = null
	modulate.a = 1.0


## Sticks into `zombie`, pointing along `direction`.
func stick(from: Weapon, zombie: Zombie, direction: Vector2) -> void:
	weapon = from
	_zombie = zombie
	_seconds = maxf(from.stats.chain_pins.stuck_seconds, 0.01)
	global_position = zombie.global_position
	rotation = direction.angle()
	var look: ShotLook = from.stats.shot_look
	size_to(from.area_scale() * (look.size if look != null else 1.0))


func advance(delta: float) -> bool:
	age += delta
	# A fallen zombie goes back to the pool and may rise elsewhere: stay where it fell.
	if _zombie != null:
		if is_instance_valid(_zombie) and not _zombie.dead:
			global_position = _zombie.global_position
		else:
			_zombie = null
	modulate.a = clampf((1.0 - age / _seconds) / FADE_SHARE, 0.0, 1.0)
	return age < _seconds
