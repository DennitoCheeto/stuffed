extends "res://tests/scenarios/run_scenario.gd"
## Scenario (spec 11 §4.3b, AC-130, #398): the evolved Comfy Cloud has its own aura look (a turning
## sewn seam, fluff tufts circling its edge, a breath) and every 2.5 s sends out a comfy wave that
## hits each zombie it passes once (20 damage) and pushes it back; bosses take the damage but are
## never pushed. The new looks use no danger colour and stay quieter than the zombies.

const SHAMBLER: EnemyStats = preload("res://data/enemies/shambler.tres")
const BIG_TED: BossDef = preload("res://data/bosses/big_ted.tres")
const COMFY: WeaponStats = preload("res://data/weapons/comfy_cloud.tres")
const PALETTE: WorldPalette = preload("res://data/art/world_palette.tres")
const TOUGH: float = 100000.0

var run: Run


func before_each() -> void:
	RecipeBook.seen.clear()
	await super()


func after_each() -> void:
	RecipeBook.seen.clear()
	super()


func _quiet_run() -> void:
	run = await start_run()
	run.spawner.active = false
	run.pickups.process_mode = Node.PROCESS_MODE_DISABLED
	disarm(first_player())
	first_player().invincible = true


func _evolve() -> ComfyCloud:
	var pool: UpgradePool = run.upgrade_pool
	var evolution: EvolutionDef = pool.evolution_into(&"comfy_cloud")
	var hero: Player = first_player()
	var base: UpgradeDef = pool.find(evolution.weapon)
	hero.add_weapon(base.weapon).level = base.top_level()
	hero.apply_upgrade(UpgradeOffer.new(pool.find(evolution.partner), 1))
	run.drop_gift_box(hero.global_position)
	await _wait_until(run.gift_screen.is_open, 1.0)
	run.gift_screen.close()
	await wait_physics_frames(1)
	return hero.weapon(&"comfy_cloud") as ComfyCloud


func _zombie(at: Vector2) -> Zombie:
	var zombie: Zombie = run.enemies.spawn(SHAMBLER, at)
	zombie.health = TOUGH
	zombie.move_speed = 0.0
	return zombie


func _wait_until(done: Callable, seconds: float) -> bool:
	for i: int in roundi(seconds * FPS):
		if done.call():
			return true
		await wait_physics_frames(1)
	return done.call()


func _wait_seconds(seconds: float) -> void:
	var until: float = run.elapsed + seconds
	await _wait_until(func() -> bool: return run.elapsed >= until, seconds * 4.0)


func _body(comfy: ComfyCloud) -> CloudProjectile:
	var mine: Array[Projectile] = run.projectiles.fired_by(comfy)
	return mine[0] as CloudProjectile if not mine.is_empty() else null


func _tufts(aura: CloudAura) -> Array[Vector2]:
	var spots: Array[Vector2] = []
	for child: Node in aura.get_children():
		var tuft: Sprite2D = child as Sprite2D
		if tuft != null and tuft.visible:
			spots.append(tuft.position)
	return spots


func test_ac130_the_aura_has_its_own_look_seam_tufts_and_breath() -> void:
	await _quiet_run()
	var comfy: ComfyCloud = await _evolve()
	await _wait_seconds(0.4)
	var body: CloudProjectile = _body(comfy)
	assert_true(body is ComfyAuraProjectile, "its own aura, not the base cloud scaled up")
	var aura: CloudAura = comfy.aura
	var tufts: Array[Vector2] = _tufts(aura)
	assert_eq(tufts.size(), COMFY.comfy_aura.tufts, "6 fluff tufts")
	var radius: float = comfy.current().area
	for at: Vector2 in tufts:
		assert_almost_eq(at.length(), radius, radius * 0.15, "along the edge")
	var sizes: Array[float] = []
	for i: int in 30:
		sizes.append(aura.breath())
		await wait_physics_frames(2)
	assert_gt(sizes.max() - sizes.min(), COMFY.comfy_aura.breath_swell, "it breathes in and out")
	var later: Array[Vector2] = _tufts(aura)
	assert_gt(later[0].distance_to(tufts[0]), 10.0, "the tufts circle")
	assert_almost_eq(
		aura.global_position, first_player().global_position, Vector2(1, 1), "around the hero"
	)


func test_ac130_a_wave_every_two_and_a_half_seconds_with_its_sound() -> void:
	await _quiet_run()
	var comfy: ComfyCloud = await _evolve()
	var aura: CloudAura = comfy.aura
	assert_eq(aura.waves, 0)
	await _wait_until(aura.is_waving, 3.5)
	assert_eq(aura.waves, 1, "the first wave")
	assert_has(Sfx.history, COMFY.comfy_aura.wave_sound, "with its whoomph")
	var started: float = run.elapsed
	await _wait_until(func() -> bool: return aura.waves == 2, 4.0)
	var gap: float = run.elapsed - started
	assert_almost_eq(gap, COMFY.comfy_aura.wave_every, 0.1, "every 2.5 s")


func test_ac130_the_wave_hits_each_zombie_once_and_pushes_it_back() -> void:
	await _quiet_run()
	var comfy: ComfyCloud = await _evolve()
	comfy.set_physics_process(false)
	var hero: Vector2 = first_player().global_position
	var reach: float = comfy.aura.wave_reach()
	assert_almost_eq(reach, 252.0, 0.5, "1.4x the cloud")
	# Outside the cloud, inside the wave; and just past the wave.
	var passed: Zombie = _zombie(hero + Vector2(220, 0))
	var beyond: Zombie = _zombie(hero + Vector2(0, reach + 40.0))
	comfy.aura.breathe_out()
	await _wait_until(func() -> bool: return passed.health < TOUGH, 1.0)
	assert_gt(passed.knockback.x, 0.0, "pushed away from the hero")
	await _wait_until(func() -> bool: return not comfy.aura.is_waving(), 1.0)
	await _wait_seconds(0.3)
	var hit: float = COMFY.comfy_aura.wave_damage * comfy.damage_scale()
	assert_almost_eq(TOUGH - passed.health, hit, 0.01, "hit once for 20")
	assert_gt(passed.global_position.distance_to(hero), 225.0, "and pushed back")
	assert_eq(beyond.health, TOUGH, "the wave stops at 1.4x the cloud")
	assert_eq(comfy.aura.wave_hits, 1)


func test_ac130_a_boss_takes_the_wave_but_is_never_pushed() -> void:
	await _quiet_run()
	var comfy: ComfyCloud = await _evolve()
	comfy.set_physics_process(false)
	var hero: Vector2 = first_player().global_position
	var ted: Zombie = run.enemies.spawn_boss(BIG_TED, hero + Vector2(220, 0))
	ted.health = TOUGH
	# Even a boss that could be pushed is not (the rule is the wave's own, not just boss data).
	ted.stats = ted.stats.duplicate() as EnemyStats
	ted.stats.knockback_taken = 1.0
	comfy.aura.breathe_out()
	await _wait_until(func() -> bool: return ted.health < TOUGH, 1.0)
	assert_lt(ted.health, TOUGH, "the boss takes the damage")
	assert_eq(ted.knockback, Vector2.ZERO, "but is never pushed")


func _floors() -> Array[Color]:
	var colors: Array[Color] = []
	for group: Array in PALETTE.floor_groups():
		for color: Color in group:
			colors.append(color)
			colors.append(color * PALETTE.dusk_tint)
	return colors


## The aura body and tufts are ProjectileLook parts (swept by test_clarity_ladder); the seam and
## the wave band are tinted in data.
func test_spec11_10_seam_and_wave_are_calm_and_quieter_than_the_zombies() -> void:
	var ink: float = WorldPalette.brightness(FeltPiece.new().outline_color)
	for color: Color in [COMFY.comfy_aura.seam_color, COMFY.comfy_aura.wave_color]:
		assert_false(UiColors.is_danger(color), "no danger colour")
		for floor_color: Color in _floors():
			var floor: float = WorldPalette.brightness(floor_color)
			var gap: float = absf(floor - WorldPalette.brightness(color))
			assert_lt(gap, absf(floor - ink), floor_color.to_html())
