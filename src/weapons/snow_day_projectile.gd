class_name SnowDayProjectile
extends SnowballProjectile
## A Snow Day snowball (spec 10 §3, looks spec 11 §4.7): a big icy snowball with a sky-blue trail
## that slows like Snowball Toss. Where it lands it pops on every zombie hit, leaves a frost patch
## on the floor and builds a snowman. The ring on the floor stays the mortar's: only the flying
## ball wears the look.


func _ball_part() -> StringName:
	return ProjectileLook.SNOW_DAY_BALL


func launch(from: Weapon, target: Vector2) -> void:
	super(from, target)
	_start_ball_trail()


func _place(progress: float) -> void:
	super(progress)
	var own: ShotLook = weapon.stats.shot_look
	if own != null:
		_thimble.scale *= own.size
	if trail != null:
		trail.global_position = _thimble.global_position


func _land() -> void:
	if trail != null:
		trail.emitting = false
	super()
	var patch: FrostPatchProjectile = manager.spawn(FrostPatchProjectile) as FrostPatchProjectile
	patch.lay(weapon, global_position, blast_radius() * weapon.stats.snowmen.patch_share)
	SnowmanProjectile.build_for(weapon, global_position)


func _landed_on(zombie: Zombie) -> void:
	super(zombie)
	var own: ShotLook = weapon.stats.shot_look
	if own != null and GameSettings.flashes:
		var pop: SparkleProjectile = manager.spawn(SparkleProjectile) as SparkleProjectile
		var color: Color = own.flash_color
		pop.pop(weapon, zombie.global_position, color, own.flash_radius, own.flash_seconds)


## The specks follow the flying ball, not the ring on the floor.
func _start_ball_trail() -> void:
	var own: ShotLook = weapon.stats.shot_look
	if own == null or own.trail_amount <= 0:
		return
	if trail == null:
		trail = _new_trail()
		trail.top_level = true
		trail.z_index = 1
		add_child(trail)
	_tune_trail(own)
	trail.global_position = _thimble.global_position
	trail.modulate.a = GameSettings.own_effects
	trail.restart()
	trail.emitting = true
