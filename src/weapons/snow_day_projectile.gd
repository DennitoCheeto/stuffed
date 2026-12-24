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


func _land() -> void:
	super()
	var patch: FrostPatchProjectile = manager.spawn(FrostPatchProjectile) as FrostPatchProjectile
	patch.lay(weapon, global_position, blast_radius() * weapon.stats.snowmen.patch_share)
	SnowmanProjectile.build_for(weapon, global_position)


func _landed_on(zombie: Zombie) -> void:
	super(zombie)
	_pop_on(zombie)
