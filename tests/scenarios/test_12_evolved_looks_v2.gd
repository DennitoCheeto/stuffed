extends "res://tests/scenarios/run_scenario.gd"
## Scenario (spec 11 §4.7, AC-132): Lasso Lash, Bowling Buttons and Cat's Cradle get Banana
## Split's four ingredients. Lasso Lash: gold stars on the zombies a lash hits, a gold rope and a
## loop around the roped zombie with a swirl behind it, and a burst of stars where the snip lands.
## Bowling Buttons: buttons that bounce onto the floor and lie there for a moment, and a strike that
## bursts into stars. Cat's Cradle: a thread that cuts zombies twangs with violet sparkles. Flashes
## off skips the star bursts. Colours and sizes: tests/unit/test_evolved_looks_v2.gd; colour sweeps:
## test_12_evolution_readability.gd and test_clarity_ladder.gd.

const SHAMBLER: EnemyStats = preload("res://data/enemies/shambler.tres")
const LASSO: WeaponStats = preload("res://data/weapons/lasso_lash.tres")
const BOWLING: WeaponStats = preload("res://data/weapons/bowling_buttons.tres")
const CRADLE: WeaponStats = preload("res://data/weapons/cats_cradle.tres")
const VOLLEY: WeaponStats = preload("res://data/weapons/pincushion_volley.tres")
const STORM: WeaponStats = preload("res://data/weapons/sewing_storm.tres")
const SNOW: WeaponStats = preload("res://data/weapons/snow_day.tres")
const HOPSCOTCH: WeaponStats = preload("res://data/weapons/hopscotch_mortar.tres")
const UNZIPPER: WeaponStats = preload("res://data/weapons/unzipper.tres")
const BOMB: WeaponStats = preload("res://data/weapons/yarn_bomb.tres")
const BEAR: WeaponStats = preload("res://data/weapons/bear_slam.tres")
## Health that no hit in these scenarios can take away.
const TOUGH: float = 100000.0

var run: Run


func before_each() -> void:
	RecipeBook.seen.clear()
	GameSettings.flashes = true
	await super()


func after_each() -> void:
	RecipeBook.seen.clear()
	GameSettings.flashes = true
	super()


func _quiet_run() -> void:
	run = await start_run()
	run.spawner.active = false
	run.pickups.process_mode = Node.PROCESS_MODE_DISABLED
	disarm(first_player())
	first_player().invincible = true
	first_player().facing = Vector2.RIGHT


## Gives player 1 the recipe of `evolved_id` and evolves it with a gift box. Returns the weapon
## (its own attacks stopped: the tests call `attack` themselves).
func _evolve(evolved_id: StringName) -> Weapon:
	var pool: UpgradePool = run.upgrade_pool
	var evolution: EvolutionDef = pool.evolution_into(evolved_id)
	var hero: Player = first_player()
	var base: UpgradeDef = pool.find(evolution.weapon)
	hero.add_weapon(base.weapon).level = base.top_level()
	hero.apply_upgrade(UpgradeOffer.new(pool.find(evolution.partner), 1))
	run.drop_gift_box(hero.global_position)
	await _wait_until(run.gift_screen.is_open, 1.0)
	run.gift_screen.close()
	await wait_physics_frames(1)
	var evolved: Weapon = hero.weapon(evolved_id)
	if evolved != null:
		evolved.set_physics_process(false)
	# Let the evolution's slow motion and first big attack pass.
	await _wait_seconds(1.5)
	return evolved


func _zombie(at: Vector2) -> Zombie:
	var zombie: Zombie = run.enemies.spawn(SHAMBLER, at)
	zombie.health = TOUGH
	zombie.max_health = TOUGH
	zombie.move_speed = 0.0
	return zombie


## Waits up to `seconds` until `done` returns true.
func _wait_until(done: Callable, seconds: float) -> bool:
	for i: int in roundi(seconds * FPS):
		if done.call():
			return true
		await wait_physics_frames(1)
	return done.call()


## Waits `seconds` of run time (slow motion right after an evolution stretches frames).
func _wait_seconds(seconds: float) -> void:
	var until: float = run.elapsed + seconds
	await _wait_until(_reached.bind(until), seconds * 4.0 + 1.0)


func _reached(until: float) -> bool:
	return run.elapsed >= until


## Star pops of `weapon` on screen right now in `color` (its alpha fades, so only rgb counts).
func _stars(weapon: Weapon, color: Color) -> Array[SparkleProjectile]:
	var found: Array[SparkleProjectile] = []
	for shot: Projectile in run.projectiles.fired_by(weapon):
		if not shot is SparkleProjectile:
			continue
		var tint: Color = shot.modulate
		var gap: float = absf(tint.r - color.r) + absf(tint.g - color.g) + absf(tint.b - color.b)
		if gap < 0.01:
			found.append(shot as SparkleProjectile)
	return found


func _floor_buttons(weapon: Weapon) -> int:
	var count: int = 0
	for shot: Projectile in run.projectiles.fired_by(weapon):
		if shot is FloorButtonProjectile:
			count += 1
	return count


func _has_floor_buttons(weapon: Weapon) -> bool:
	return _floor_buttons(weapon) > 0


func _is_idle(lasso: LassoLash) -> bool:
	return not lasso.rope.is_busy()


func _has_strike(bowling: BowlingButtons) -> bool:
	return bowling.lane.strikes > 0


func _has_twang(cradle: CatsCradle) -> bool:
	return cradle.threads.twangs > 0


func test_ac132_a_lash_pops_gold_stars_on_the_zombies_it_hits() -> void:
	await _quiet_run()
	var lasso: LassoLash = await _evolve(&"lasso_lash") as LassoLash
	var hero: Vector2 = first_player().global_position
	for i: int in 8:
		_zombie(hero + Vector2(110, -70 + i * 20))
	assert_true(lasso.attack())
	var stars: Array[SparkleProjectile] = _stars(lasso, LASSO.shot_look.flash_color)
	assert_eq(stars.size(), LASSO.lasso_throw.lash_pops, "a star on hit zombies, at most 5")


func test_ac132_the_roped_zombie_gets_a_loop_a_swirl_and_a_snip_burst() -> void:
	await _quiet_run()
	var lasso: LassoLash = await _evolve(&"lasso_lash") as LassoLash
	var rules: LassoThrow = LASSO.lasso_throw
	var roped: Zombie = _zombie(first_player().global_position + Vector2(rules.swing_radius, 0))
	assert_eq(lasso.rope.loop_radius(), 0.0, "no loop while idle")
	assert_true(lasso.rope.rope_in(Vector2.RIGHT))
	await _wait_seconds(rules.swing_seconds * 0.5)
	assert_gt(lasso.rope.loop_radius(), roped.radius(), "a rope loop around the roped zombie")
	var swirl: PackedVector2Array = lasso.rope.swirl()
	assert_gt(swirl.size(), 3, "a swirl behind it")
	assert_lte(swirl.size(), rules.swirl_spots, "a short one")
	assert_gt(swirl[0].distance_to(swirl[swirl.size() - 1]), 20.0, "along its path")
	await _wait_until(_is_idle.bind(lasso), 2.0)
	var landed: Vector2 = roped.position
	var stars: Array[SparkleProjectile] = _stars(lasso, rules.snip_color)
	assert_eq(stars.size(), rules.snip_stars + 1, "one big star and a ring of small ones")
	var biggest: float = 0.0
	for star: SparkleProjectile in stars:
		biggest = maxf(biggest, star.radius())
	assert_gt(biggest, LASSO.shot_look.flash_radius, "the snip pop is bigger than a hit pop")
	await wait_physics_frames(6)
	var flying: int = 0
	for star: SparkleProjectile in stars:
		if star.drift != Vector2.ZERO and star.global_position.distance_to(landed) > 12.0:
			flying += 1
	assert_eq(flying, rules.snip_stars, "the small stars fly out")


func test_ac132_bowling_buttons_bounce_onto_the_floor_and_lie_there_a_moment() -> void:
	await _quiet_run()
	var bowling: BowlingButtons = await _evolve(&"bowling_buttons") as BowlingButtons
	_zombie(first_player().global_position + Vector2(120, 0))
	assert_true(bowling.attack())
	assert_true(await _wait_until(_has_floor_buttons.bind(bowling), 2.0), "buttons land")
	var count: int = _floor_buttons(bowling)
	assert_eq(count, BOWLING.levels[0].count, "every button lies on the floor")
	await _wait_seconds(BOWLING.zombie_bowling.floor_seconds * 0.5)
	assert_gt(_floor_buttons(bowling), 0, "still there half way")
	await _wait_seconds(BOWLING.zombie_bowling.floor_seconds * 0.5 + 0.1)
	assert_eq(_floor_buttons(bowling), 0, "gone after half a second")


func test_ac132_a_strike_bursts_into_blue_stars() -> void:
	await _quiet_run()
	var bowling: BowlingButtons = await _evolve(&"bowling_buttons") as BowlingButtons
	var hero: Vector2 = first_player().global_position
	var front: Zombie = _zombie(hero + Vector2(300, 0))
	var gap: float = front.radius() * 2.0 + 2.0
	for angle: float in [0.0, PI / 4.0, -PI / 4.0]:
		_zombie(front.position + Vector2.from_angle(angle) * gap)
	var rules: ZombieBowling = BOWLING.zombie_bowling
	assert_eq(_stars(bowling, rules.strike_color).size(), 0, "no stars before")
	bowling.lane.tumble(front, Vector2.RIGHT)
	assert_true(await _wait_until(_has_strike.bind(bowling), 1.0), "a strike")
	assert_eq(_stars(bowling, rules.strike_color).size(), rules.strike_stars, "a burst of stars")


func test_ac132_a_cutting_thread_twangs_with_violet_sparkles() -> void:
	await _quiet_run()
	var cradle: CatsCradle = await _evolve(&"cats_cradle") as CatsCradle
	var hero: Vector2 = first_player().global_position
	_zombie(hero + Vector2(40, 255))
	cradle.threads.add(hero + Vector2(-150, 250), hero + Vector2(150, 250))
	assert_true(await _wait_until(_has_twang.bind(cradle), 1.0), "the thread twangs as it cuts")
	var rules: YarnCradle = CRADLE.yarn_cradle
	var stars: Array[SparkleProjectile] = _stars(cradle, rules.twang_color)
	assert_eq(stars.size(), rules.twang_sparkles, "sparkles along the thread")
	for star: SparkleProjectile in stars:
		assert_almost_eq(star.global_position.y, hero.y + 250.0, 1.0, "on the thread")


func test_ac132_a_thread_cutting_nobody_stays_quiet() -> void:
	await _quiet_run()
	var cradle: CatsCradle = await _evolve(&"cats_cradle") as CatsCradle
	var hero: Vector2 = first_player().global_position
	cradle.threads.add(hero + Vector2(-150, 250), hero + Vector2(150, 250))
	await _wait_seconds(1.1)
	assert_eq(cradle.threads.twangs, 0, "no zombie, no twang")


func test_ac132_flashes_off_skips_the_star_bursts() -> void:
	await _quiet_run()
	var lasso: LassoLash = await _evolve(&"lasso_lash") as LassoLash
	GameSettings.flashes = false
	var rules: LassoThrow = LASSO.lasso_throw
	var hero: Vector2 = first_player().global_position
	_zombie(hero + Vector2(rules.swing_radius, 0))
	assert_true(lasso.attack())
	assert_true(lasso.rope.rope_in(Vector2.RIGHT))
	await _wait_until(_is_idle.bind(lasso), 2.0)
	assert_eq(lasso.rope.snips, 1, "the snip still lands")
	var shown: int = 0
	for shot: Projectile in run.projectiles.fired_by(lasso):
		if shot is SparkleProjectile:
			shown += 1
	assert_eq(shown, 0, "but no stars")


func _count(weapon: Weapon, kind: Script) -> int:
	var count: int = 0
	for shot: Projectile in run.projectiles.fired_by(weapon):
		if shot.get_script() == kind:
			count += 1
	return count


func _has(weapon: Weapon, kind: Script) -> bool:
	return _count(weapon, kind) > 0


func _has_thread(volley: PincushionVolley) -> bool:
	return not volley.threads.threads.is_empty()


func _has_snapped(storm: SewingStorm) -> bool:
	for needle: StormNeedleProjectile in storm.needles():
		if needle.snaps > 0:
			return true
	return false


func test_ac133_volley_pins_stick_in_the_zombie_for_a_moment() -> void:
	await _quiet_run()
	var volley: PincushionVolley = await _evolve(&"pincushion_volley") as PincushionVolley
	_zombie(first_player().global_position + Vector2(150, 0))
	assert_true(volley.attack())
	assert_true(await _wait_until(_has.bind(volley, StuckPinProjectile), 1.0), "a pin sticks")
	await _wait_seconds(VOLLEY.chain_pins.stuck_seconds + 0.2)
	assert_eq(_count(volley, StuckPinProjectile), 0, "only for a moment")


func test_ac133_a_chain_jump_draws_a_silver_zigzag_between_the_zombies() -> void:
	await _quiet_run()
	var volley: PincushionVolley = await _evolve(&"pincushion_volley") as PincushionVolley
	var weak: Zombie = _zombie(first_player().global_position + Vector2(150, 0))
	weak.health = 1.0
	var fell_at: Vector2 = weak.global_position
	var half: float = deg_to_rad(VOLLEY.chain_pins.spread_degrees) / 2.0
	var next: Zombie = _zombie(fell_at + Vector2.from_angle(half) * 90.0)
	assert_true(volley.attack())
	assert_true(await _wait_until(_has_thread.bind(volley), 1.0), "a thread for the jump")
	var thread: Dictionary = volley.threads.threads[0]
	assert_almost_eq(thread["from"], fell_at, Vector2(1, 1), "from the fallen zombie")
	assert_almost_eq(thread["to"], next.global_position, Vector2(25, 25), "to the next one")
	var zigzag: PackedVector2Array = volley.threads.zigzag(Vector2.ZERO, Vector2(100, 0))
	assert_eq(zigzag[zigzag.size() - 1], Vector2(100, 0))
	assert_ne(zigzag[1].y, 0.0, "it zig-zags")
	await _wait_seconds(VOLLEY.chain_pins.thread_seconds + 0.2)
	assert_false(_has_thread(volley), "a quick one")


func test_ac133_storm_needles_trail_tails_and_the_stitch_up_pops() -> void:
	await _quiet_run()
	var storm: SewingStorm = await _evolve(&"sewing_storm") as SewingStorm
	var hero: Vector2 = first_player().global_position
	for i: int in 12:
		_zombie(hero + Vector2.from_angle(TAU * i / 12.0) * 150.0)
	assert_true(storm.attack())
	await wait_process_frames(2)
	var needles: int = storm.needles().size()
	assert_eq(storm.threads.tails.size(), needles * 6, "a tail behind every needle")
	assert_true(storm.attack(), "fling")
	assert_true(await _wait_until(_has_snapped.bind(storm), 2.0))
	assert_gt(_stars(storm, STORM.stitch_up.pop_color).size(), 0, "a pop on the stitch-up")


func test_ac133_snow_day_pops_leaves_frost_and_builds_bigger_snowmen() -> void:
	await _quiet_run()
	var snow: SnowDay = await _evolve(&"snow_day") as SnowDay
	_zombie(first_player().global_position + Vector2(200, 0))
	assert_true(snow.attack())
	assert_true(await _wait_until(_has.bind(snow, FrostPatchProjectile), 2.0), "frost")
	assert_gt(_stars(snow, SNOW.shot_look.flash_color).size(), 0, "a pop on the hit")
	await _wait_seconds(SNOW.snowmen.build_seconds + 0.1)
	var man: SnowmanProjectile = snow.snowmen()[0]
	var plain: float = ProjectileLook.DRAW_SCALE / FeltAtlas.BAKE_SCALE
	assert_gt(man.scale.x, plain * 1.3, "a bigger snowman")
	await _wait_seconds(SNOW.snowmen.patch_seconds)
	assert_eq(_count(snow, FrostPatchProjectile), 0, "the frost melts after a second")


func test_ac133_flashes_off_skips_the_stitch_up_and_snowball_pops() -> void:
	await _quiet_run()
	var storm: SewingStorm = await _evolve(&"sewing_storm") as SewingStorm
	GameSettings.flashes = false
	var hero: Vector2 = first_player().global_position
	for i: int in 12:
		_zombie(hero + Vector2.from_angle(TAU * i / 12.0) * 150.0)
	storm.attack()
	storm.attack()
	assert_true(await _wait_until(_has_snapped.bind(storm), 2.0))
	assert_eq(_count(storm, SparkleProjectile), 0)


func _squares(weapon: Weapon) -> Array[int]:
	var numbers: Array[int] = []
	for shot: Projectile in run.projectiles.fired_by(weapon):
		if shot is ChalkSquareProjectile:
			numbers.append((shot as ChalkSquareProjectile).number)
	numbers.sort()
	return numbers


func _has_third_square(weapon: Weapon) -> bool:
	return _squares(weapon).has(3)


func _seam(weapon: Weapon) -> ZipperSeam:
	return (weapon as Unzipper).seam


func _is_open(seam: ZipperSeam) -> bool:
	return not seam.wedge().is_empty()


func _has_shut(seam: ZipperSeam) -> bool:
	return seam.shuts > 0


func test_ac134_hopscotch_chalks_squares_one_two_three_with_stars_at_the_end() -> void:
	await _quiet_run()
	var mortar: Weapon = await _evolve(&"hopscotch_mortar")
	_zombie(first_player().global_position + Vector2(150, 0))
	assert_true(mortar.attack())
	assert_true(await _wait_until(_has_third_square.bind(mortar), 4.0), "three landings")
	var numbers: Array[int] = _squares(mortar)
	assert_has(numbers, 1)
	assert_has(numbers, 2)
	assert_gt(_stars(mortar, HOPSCOTCH.hopscotch.star_color).size(), 0, "stars on the last one")
	await _wait_seconds(HOPSCOTCH.hopscotch.square_seconds + 0.2)
	assert_eq(_squares(mortar).size(), 0, "the chalk fades away")


func test_ac134_unzipper_shows_an_open_seam_that_zips_shut_with_sparkles() -> void:
	await _quiet_run()
	var zipper: Weapon = await _evolve(&"unzipper")
	var seam: ZipperSeam = _seam(zipper)
	assert_true(zipper.attack())
	assert_true(await _wait_until(_is_open.bind(seam), 1.0), "an open seam between the halves")
	assert_true(await _wait_until(_has_shut.bind(seam), 3.0), "it zips shut")
	assert_eq(seam.wedge().size(), 0, "closed")
	var rules: ZipperSweep = UNZIPPER.zipper_sweep
	assert_gte(_stars(zipper, rules.seam_color).size(), rules.seam_sparkles, "a sparkle line")


func test_ac134_the_yarn_bomb_knot_pops_into_yarn_bits() -> void:
	await _quiet_run()
	var bomb: Weapon = await _evolve(&"yarn_bomb")
	_zombie(first_player().global_position + Vector2(200, 0))
	assert_true(bomb.attack())
	var rules: YarnTangle = BOMB.yarn_tangle
	var popped: Callable = func() -> bool: return _stars(bomb, rules.bit_color).size() >= rules.bits
	assert_true(await _wait_until(popped, rules.delay + 3.0), "a big burst of bits")


func test_ac134_bear_slam_leaves_paw_prints_that_fade() -> void:
	await _quiet_run()
	var slam: Weapon = await _evolve(&"bear_slam")
	_zombie(first_player().global_position + Vector2(70, 0))
	for i: int in BEAR.ground_slam.every:
		assert_true(slam.attack())
	var widest: float = 0.0
	for shot: Projectile in run.projectiles.fired_by(slam):
		if shot is PawPrintProjectile:
			widest = maxf(widest, shot.scale.x)
	var small: float = ProjectileLook.DRAW_SCALE / FeltAtlas.BAKE_SCALE
	assert_gt(widest, small * 1.5, "a big print under the slam")
	await _wait_seconds(BEAR.ground_slam.print_seconds + 0.2)
	assert_eq(_count(slam, PawPrintProjectile), 0, "the prints fade")
