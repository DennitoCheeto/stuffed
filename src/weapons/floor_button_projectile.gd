class_name FloorButtonProjectile
extends Projectile
## A Bowling Buttons button that is done flying (spec 11 §4.7): it bounces once, rolls a little
## further, slowing down, and lies on the floor for `ZombieBowling.floor_seconds`, fading out at
## the end. Only a look, it hurts nothing. A pooled sprite on the own-shots layer, under the zombies.

## How much bigger it gets at the top of its bounce, and when that is (share of its time).
const BOUNCE: float = 0.3
const BOUNCE_AT: float = 0.25
## Its last share of time it fades out.
const FADE_SHARE: float = 0.4

## Seconds since it landed.
var age: float = 0.0

var _seconds: float = 0.5
var _from: Vector2 = Vector2.ZERO
var _to: Vector2 = Vector2.ZERO
var _spin: float = 0.0
var _size: Vector2 = Vector2.ONE


func _init() -> void:
	ProjectileLook.apply(self, ProjectileLook.BOWLING_BUTTON)


func layer() -> Layer:
	return Layer.MARKS


func reset() -> void:
	super()
	age = 0.0
	modulate.a = 1.0


## Lands at `at`, moving towards `direction`, spinning at `spin` (radians per second).
func drop(from: Weapon, at: Vector2, direction: Vector2, spin: float) -> void:
	weapon = from
	var bowling: ZombieBowling = from.stats.zombie_bowling
	_seconds = maxf(bowling.floor_seconds, 0.01)
	_from = at
	_to = at + direction.normalized() * bowling.floor_roll
	_spin = spin
	global_position = at
	rotation = randf() * TAU
	var look: ShotLook = from.stats.shot_look
	size_to(from.area_scale() * (look.size if look != null else 1.0))
	_size = scale


func advance(delta: float) -> bool:
	age += delta
	var done: float = minf(age / _seconds, 1.0)
	var roll: float = 1.0 - pow(1.0 - minf(done / BOUNCE_AT / 2.0, 1.0), 2.0)
	global_position = _from.lerp(_to, roll)
	rotation += _spin * delta * (1.0 - roll)
	var hop: float = sin(PI * minf(done / (BOUNCE_AT * 2.0), 1.0))
	scale = _size * (1.0 + BOUNCE * hop)
	modulate.a = clampf((1.0 - done) / FADE_SHARE, 0.0, 1.0)
	return age < _seconds
