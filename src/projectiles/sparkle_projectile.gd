class_name SparkleProjectile
extends Projectile
## The hit flash of an evolved weapon's shot: a soft felt star that pops open and fades where a
## zombie was hit. Only a look, it hurts nothing. Size, colour and time come from the ShotLook, or
## from the caller (`pop`, `burst`: a lasso snip, a strike, a thread's twang). A star of a burst
## drifts outwards while it fades.

## How big it starts, as a share of its full size.
const START_SIZE: float = 0.5

## How fast it drifts (pixels per second; slows down to a stop as it fades).
var drift: Vector2 = Vector2.ZERO

var _color: Color = Color.WHITE
var _full_scale: Vector2 = Vector2.ONE
var _seconds: float = 0.2
var _age: float = 0.0


func _init() -> void:
	ProjectileLook.apply(self, ProjectileLook.SPARKLE)
	_full_scale = scale


func layer() -> Layer:
	return Layer.POPS


func reset() -> void:
	super()
	_age = 0.0
	drift = Vector2.ZERO


## Pops open at `at` in the look of `shot`.
func launch(shot: Projectile, at: Vector2) -> void:
	var look: ShotLook = shot.look
	pop(shot.weapon, at, look.flash_color, look.flash_radius, look.flash_seconds)


## Pops open at `at`: `color`, `radius` on screen, gone after `seconds`, drifting at `speed`.
func pop(
	from: Weapon,
	at: Vector2,
	color: Color,
	radius_px: float,
	seconds: float,
	speed: Vector2 = Vector2.ZERO
) -> void:
	weapon = from
	global_position = at
	rotation = randf() * TAU
	drift = speed
	_color = color
	_seconds = maxf(seconds, 0.01)
	var share: float = radius_px / ProjectileLook.SPARKLE_RADIUS
	_full_scale = Vector2.ONE * _unit_scale() * share
	_show(0.0)


## `count` stars flying out from `at` in a ring (skipped with Flashes off). Returns the stars.
static func burst(
	shots: ProjectileManager,
	from: Weapon,
	at: Vector2,
	count: int,
	color: Color,
	radius_px: float,
	seconds: float,
	speed: float
) -> Array[SparkleProjectile]:
	var stars: Array[SparkleProjectile] = []
	if shots == null or not GameSettings.flashes:
		return stars
	var turn: float = randf() * TAU
	for i: int in count:
		var star: SparkleProjectile = shots.spawn(SparkleProjectile) as SparkleProjectile
		var way: Vector2 = Vector2.from_angle(turn + TAU * i / maxf(count, 1))
		star.pop(from, at + way * radius_px * 0.5, color, radius_px, seconds, way * speed)
		stars.append(star)
	return stars


## On-screen radius right now.
func radius() -> float:
	return scale.x / _unit_scale() * ProjectileLook.SPARKLE_RADIUS


func advance(delta: float) -> bool:
	_age += delta
	var done: float = _age / _seconds
	global_position += drift * delta * (1.0 - minf(done, 1.0))
	_show(minf(done, 1.0))
	return done < 1.0


func _show(done: float) -> void:
	scale = _full_scale * lerpf(START_SIZE, 1.0, sqrt(done))
	modulate = Color(_color, _color.a * (1.0 - done))


## The scale at which a part shows at its on-screen size.
static func _unit_scale() -> float:
	return ProjectileLook.DRAW_SCALE / FeltAtlas.BAKE_SCALE
