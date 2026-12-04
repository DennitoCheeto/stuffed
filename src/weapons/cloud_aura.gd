class_name CloudAura
extends Node2D
## The evolved Comfy Cloud's aura (spec 11 §4.3b, #398): the breath, the turning sewn seam and the
## fluff tufts circling its edge, and the comfy wave. Every `ComfyAura.wave_every` seconds a ring
## of fluff rolls out from the hero; each zombie it passes is hit once and pushed back (bosses only
## take the damage). Seam and wave band are one draw call each, the tufts pooled sprites of one felt
## part (they batch). On the own-shots layer, under the zombies.

const NAME: StringName = &"CloudAura"

## The Comfy Cloud whose aura this is (its numbers, its hero, its tally row).
var weapon: Weapon
## Waves so far, and zombie hits by waves so far (for tests).
var waves: int = 0
var wave_hits: int = 0

## Seconds until the next wave, and seconds since the current wave started (< 0 = none rolling).
var _wave_in: float = -1.0
var _wave_age: float = -1.0
var _hit: Dictionary[int, bool] = {}
var _time: float = 0.0
var _tufts: Array[Sprite2D] = []
var _wave_tufts: Array[Sprite2D] = []


func _init() -> void:
	name = NAME
	top_level = true
	z_as_relative = false
	z_index = WorldLayers.OWN_SHOTS


func aura() -> ComfyAura:
	return weapon.stats.comfy_aura if weapon != null and weapon.stats != null else null


## How much bigger than its size the aura is right now (1 = at rest; it breathes in and out).
func breath() -> float:
	var numbers: ComfyAura = aura()
	if numbers == null or numbers.breath_seconds <= 0.0:
		return 1.0
	return 1.0 + numbers.breath_swell * sin(TAU * _time / numbers.breath_seconds)


## The cloud's radius right now, breath included.
func radius() -> float:
	return weapon.current().area * breath()


## How far out the wave reaches at its end (Big Spool included through the cloud's area).
func wave_reach() -> float:
	var numbers: ComfyAura = aura()
	return weapon.current().area * numbers.wave_reach if numbers != null else 0.0


func is_waving() -> bool:
	return _wave_age >= 0.0


## The rolling wave's radius right now (0 when none rolls).
func wave_radius() -> float:
	var numbers: ComfyAura = aura()
	if numbers == null or not is_waving():
		return 0.0
	return wave_reach() * minf(_wave_age / maxf(numbers.wave_seconds, 0.001), 1.0)


## Seconds until the next wave starts.
func next_wave_in() -> float:
	return _wave_in


## Starts a wave now (the timer starts over).
func breathe_out() -> void:
	var numbers: ComfyAura = aura()
	if numbers == null:
		return
	_wave_in = numbers.wave_every
	_wave_age = 0.0
	_hit.clear()
	waves += 1
	Sfx.play(numbers.wave_sound)


func _physics_process(delta: float) -> void:
	var numbers: ComfyAura = aura()
	if numbers == null or weapon.player == null:
		return
	_time += delta
	if weapon.player.is_dead():
		_wave_age = -1.0
		return
	if _wave_in < 0.0:
		_wave_in = numbers.wave_every
	if is_waving():
		_wave_age += delta
		_roll(numbers)
		if _wave_age >= numbers.wave_seconds:
			_wave_age = -1.0
	_wave_in -= delta
	if _wave_in <= 0.0:
		breathe_out()
		_roll(numbers)


## Hits every zombie the wave has reached that it hasn't hit yet.
func _roll(numbers: ComfyAura) -> void:
	var manager: EnemyManager = weapon.enemies()
	var reach: float = wave_radius()
	if manager == null or reach <= 0.0:
		return
	var center: Vector2 = weapon.origin()
	var damage: float = numbers.wave_damage * weapon.damage_scale()
	for zombie: Zombie in manager.query_circle(center, reach):
		var id: int = zombie.get_instance_id()
		if zombie.dead or _hit.has(id):
			continue
		_hit[id] = true
		wave_hits += 1
		var push: Vector2 = Vector2.ZERO
		if not zombie.is_boss():
			push = center.direction_to(zombie.position) * numbers.wave_push
		manager.damage(zombie, damage, push, weapon)


func _process(_delta: float) -> void:
	var numbers: ComfyAura = aura()
	if numbers == null or weapon.player == null:
		return
	modulate.a = GameSettings.own_effects
	global_position = weapon.origin()
	_place_tufts(numbers)
	queue_redraw()


## The tufts circling the edge, and the ones riding on the wave.
func _place_tufts(numbers: ComfyAura) -> void:
	_grow(_tufts, numbers.tufts)
	var edge: float = radius() - numbers.tuft_size * 0.6
	for i: int in _tufts.size():
		var angle: float = TAU * i / _tufts.size() + numbers.tuft_turn * _time
		_show(_tufts[i], Vector2.from_angle(angle) * edge, numbers.tuft_size, numbers.tuft_opacity)
	_grow(_wave_tufts, numbers.wave_tufts)
	var reach: float = wave_radius()
	var fade: float = 1.0 - reach / maxf(wave_reach(), 0.001)
	for i: int in _wave_tufts.size():
		var tuft: Sprite2D = _wave_tufts[i]
		tuft.visible = is_waving()
		if tuft.visible:
			var at: Vector2 = Vector2.from_angle(TAU * (i + 0.5) / _wave_tufts.size()) * reach
			_show(tuft, at, numbers.wave_tuft_size, numbers.tuft_opacity * fade)


func _grow(sprites: Array[Sprite2D], wanted: int) -> void:
	while sprites.size() < wanted:
		var sprite: Sprite2D = Sprite2D.new()
		ProjectileLook.apply(sprite, ProjectileLook.COMFY_TUFT)
		sprite.set_meta(&"base", sprite.scale)
		add_child(sprite)
		sprites.append(sprite)


func _show(sprite: Sprite2D, at: Vector2, size: float, opacity: float) -> void:
	sprite.visible = true
	sprite.position = at
	var base: Vector2 = sprite.get_meta(&"base") as Vector2
	sprite.scale = base * size / ProjectileLook.CLOUD_RADIUS
	sprite.self_modulate.a = opacity


## The sewn dashed seam around the edge (turning slowly), and the wave's soft band.
func _draw() -> void:
	var numbers: ComfyAura = aura()
	if numbers == null or weapon.player == null:
		return
	var dashes: int = maxi(numbers.seam_dashes, 1)
	var edge: float = radius()
	var turn: float = numbers.seam_turn * _time
	var points: PackedVector2Array = []
	for i: int in dashes:
		var start: float = turn + TAU * i / dashes
		var end: float = start + TAU / dashes * 0.55
		points.append(Vector2.from_angle(start) * edge)
		points.append(Vector2.from_angle(end) * edge)
	draw_multiline(points, numbers.seam_color, numbers.seam_width)
	if is_waving():
		var color: Color = numbers.wave_color
		color.a *= 1.0 - wave_radius() / maxf(wave_reach(), 0.001)
		draw_arc(Vector2.ZERO, wave_radius(), 0.0, TAU, 64, color, numbers.wave_width)
