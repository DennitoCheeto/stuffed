class_name PawPrintProjectile
extends Projectile
## The honey paw print Bear Slam leaves on the floor (spec 11 §4.7): small under each swipe, big
## under a ground slam, fading out. Only a look: it hurts nothing. A pooled sprite on the own-shots
## layer, under the zombies.

## Its last share of time it fades out.
const FADE_SHARE: float = 0.6

## Seconds since it was stamped.
var age: float = 0.0

var _seconds: float = 1.0
var _opacity: float = 0.6


func _init() -> void:
	ProjectileLook.apply(self, ProjectileLook.PAW_PRINT)


func layer() -> Layer:
	return Layer.MARKS


func reset() -> void:
	super()
	age = 0.0
	modulate = Color.WHITE


## Stamps a print `radius` pixels wide from its middle at `at`, toes towards `direction`.
func stamp(from: Weapon, at: Vector2, direction: Vector2, radius: float) -> void:
	weapon = from
	var rules: GroundSlam = from.stats.ground_slam
	_seconds = maxf(rules.print_seconds, 0.01)
	_opacity = rules.print_color.a
	ProjectileLook.apply(self, ProjectileLook.PAW_PRINT, radius / ProjectileLook.PAW_PRINT_RADIUS)
	global_position = at
	rotation = direction.angle() + PI / 2.0
	modulate = rules.print_color


func advance(delta: float) -> bool:
	age += delta
	modulate.a = _opacity * clampf((1.0 - age / _seconds) / FADE_SHARE, 0.0, 1.0)
	return age < _seconds
