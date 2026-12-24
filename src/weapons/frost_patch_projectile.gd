class_name FrostPatchProjectile
extends Projectile
## The frost a Snow Day snowball leaves on the floor where it lands (spec 11 §4.7), for
## `Snowmen.patch_seconds`, fading out at the end. Only a look: it hurts and slows nothing. A pooled
## sprite on the own-shots layer, under the zombies.

## Its last share of time it fades out.
const FADE_SHARE: float = 0.5

## Seconds since the snowball landed.
var age: float = 0.0

var _seconds: float = 1.0
var _opacity: float = 0.6


func _init() -> void:
	ProjectileLook.apply(self, ProjectileLook.FROST)


func layer() -> Layer:
	return Layer.MARKS


func reset() -> void:
	super()
	age = 0.0
	modulate = Color.WHITE


## Lies at `at`, `radius` pixels wide from its middle.
func lay(from: Weapon, at: Vector2, radius: float) -> void:
	weapon = from
	var rules: Snowmen = from.stats.snowmen
	_seconds = maxf(rules.patch_seconds, 0.01)
	_opacity = rules.patch_color.a
	global_position = at
	rotation = randf() * TAU
	size_to(radius / ProjectileLook.FROST_RADIUS)
	modulate = rules.patch_color


func advance(delta: float) -> bool:
	age += delta
	modulate.a = _opacity * clampf((1.0 - age / _seconds) / FADE_SHARE, 0.0, 1.0)
	return age < _seconds
