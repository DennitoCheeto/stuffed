class_name ChalkSquareProjectile
extends Projectile
## The chalk hopscotch square a Hopscotch Mortar thimble leaves where it lands (spec 11 §4.7), with
## its number (1, 2, 3), fading out. Only a look: it hurts nothing. A pooled sprite on the own-shots
## layer, under the zombies.

## Its last share of time it fades out.
const FADE_SHARE: float = 0.5

## Seconds since the landing.
var age: float = 0.0
## The number drawn in it.
var number: int = 1

var _seconds: float = 1.0
var _opacity: float = 0.8


func _init() -> void:
	ProjectileLook.apply(self, ProjectileLook.CHALK_SQUARES[0])


func layer() -> Layer:
	return Layer.MARKS


func reset() -> void:
	super()
	age = 0.0
	modulate = Color.WHITE


## Chalks square `count` (1 = the first landing) at `at`, for a blast of `radius` pixels.
func chalk(from: Weapon, at: Vector2, radius: float, count: int) -> void:
	weapon = from
	var rules: HopscotchHops = from.stats.hopscotch
	number = clampi(count, 1, ProjectileLook.CHALK_SQUARES.size())
	ProjectileLook.apply(
		self,
		ProjectileLook.CHALK_SQUARES[number - 1],
		radius * rules.square_share / ProjectileLook.CHALK_SIDE
	)
	_seconds = maxf(rules.square_seconds, 0.01)
	_opacity = rules.chalk_color.a
	global_position = at
	modulate = rules.chalk_color


func advance(delta: float) -> bool:
	age += delta
	modulate.a = _opacity * clampf((1.0 - age / _seconds) / FADE_SHARE, 0.0, 1.0)
	return age < _seconds
