class_name ZipperSeam
extends Node2D
## Where Unzipper's two halves meet again (spec 11 §4.6). The halves tell it every zombie they
## sweep over (`sweep`); when they snap shut (`zip_shut`) each of those still standing takes the
## zip-shut hit, once. While the halves are apart it draws the open seam between them on the floor,
## and as they meet a sparkle line zips it shut (spec 11 §4.7).
## The halves find it by node name, so they never refer to the weapon's class (script cycles leak
## resources).

const NAME: StringName = &"ZipperSeam"

## The weapon whose seam this is (its numbers and its tally row).
var weapon: Weapon
## Zip-shuts so far, and zombies they hit (for tests).
var shuts: int = 0
var shut_hits: int = 0

## Zombie instance id → zombie, swept since the beam opened.
var _swept: Dictionary[int, Zombie] = {}
var _flash_from: Vector2 = Vector2.ZERO
var _flash_to: Vector2 = Vector2.ZERO
var _flash_left: float = 0.0
## Half (-1 or 1) → its angle right now, and where the seam starts and how long it is.
var _halves: Dictionary[float, float] = {}
var _origin: Vector2 = Vector2.ZERO
var _reach: float = 0.0


func _init() -> void:
	name = NAME
	top_level = true
	z_as_relative = false
	z_index = WorldLayers.OWN_SHOTS


## A new beam opens: forget the last one's zombies.
func begin() -> void:
	_swept.clear()
	_halves.clear()
	queue_redraw()


## A half tells where it points (every frame).
func show_half(side: float, from: Vector2, angle: float, reach: float) -> void:
	_halves[side] = angle
	_origin = from
	_reach = reach


## The open seam between the halves: origin and an arc (empty while they are together).
func wedge() -> PackedVector2Array:
	var rules: ZipperSweep = _sweep_rules()
	if rules == null or _halves.size() < 2:
		return PackedVector2Array()
	var gap: float = angle_difference(_halves[-1.0], _halves[1.0])
	if absf(gap) < 0.06:
		return PackedVector2Array()
	var points: PackedVector2Array = [_origin]
	for i: int in rules.wedge_steps + 1:
		var angle: float = _halves[-1.0] + gap * i / rules.wedge_steps
		points.append(_origin + Vector2.from_angle(angle) * _reach * rules.wedge_reach)
	return points


func sweep(zombie: Zombie) -> void:
	_swept[zombie.get_instance_id()] = zombie


## Zombies swept so far (still standing).
func swept() -> Array[Zombie]:
	var result: Array[Zombie] = []
	for zombie: Zombie in _swept.values():
		if is_instance_valid(zombie) and not zombie.dead:
			result.append(zombie)
	return result


## The halves met along `from` → `to`: every swept zombie takes the zip-shut hit.
func zip_shut(from: Vector2, to: Vector2) -> void:
	var sweep_rules: ZipperSweep = _sweep_rules()
	var manager: EnemyManager = weapon.enemies() if weapon != null else null
	if sweep_rules == null or manager == null:
		return
	shuts += 1
	Sfx.play(sweep_rules.shut_sound)
	var damage: float = sweep_rules.shut_damage * weapon.damage_scale()
	for zombie: Zombie in swept():
		shut_hits += 1
		var push: Vector2 = Vector2.ZERO
		if not zombie.is_boss():
			push = from.direction_to(zombie.position) * sweep_rules.shut_push
		manager.damage(zombie, damage, push, weapon)
	_swept.clear()
	_halves.clear()
	_sparkle_line(from, to, sweep_rules)
	_flash_from = from
	_flash_to = to
	_flash_left = sweep_rules.seam_seconds


func _sparkle_line(from: Vector2, to: Vector2, rules: ZipperSweep) -> void:
	var shots: ProjectileManager = weapon.projectiles()
	if shots == null or not GameSettings.flashes:
		return
	for i: int in rules.seam_sparkles:
		var star: SparkleProjectile = shots.spawn(SparkleProjectile) as SparkleProjectile
		var at: Vector2 = from.lerp(to, (i + 1.0) / (rules.seam_sparkles + 1.0))
		var color: Color = rules.seam_color
		star.pop(weapon, at, color, rules.seam_sparkle_radius, rules.seam_seconds * 1.6)


func _sweep_rules() -> ZipperSweep:
	return weapon.stats.zipper_sweep if weapon != null and weapon.stats != null else null


func _process(delta: float) -> void:
	if _flash_left <= 0.0:
		if not _halves.is_empty():
			modulate.a = GameSettings.own_effects
			queue_redraw()
		return
	_flash_left = maxf(_flash_left - delta, 0.0)
	modulate.a = GameSettings.own_effects
	queue_redraw()


func _draw() -> void:
	var sweep_rules: ZipperSweep = _sweep_rules()
	if sweep_rules == null:
		return
	var open: PackedVector2Array = wedge()
	if not open.is_empty():
		draw_colored_polygon(open, sweep_rules.wedge_color)
		# Stitches along the far edge of the open seam.
		draw_multiline(open.slice(1), sweep_rules.seam_color, sweep_rules.seam_width * 0.5)
	if _flash_left <= 0.0:
		return
	var color: Color = sweep_rules.seam_color
	color.a *= _flash_left / maxf(sweep_rules.seam_seconds, 0.001)
	draw_line(_flash_from, _flash_to, color, sweep_rules.seam_width)
