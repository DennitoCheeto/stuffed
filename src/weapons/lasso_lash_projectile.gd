class_name LassoLashProjectile
extends WhipProjectile
## One lash of Lasso Lash: hurts every zombie in its arc at once like a whip lash, in a thick gold
## rope (its evolved look, with a glitter trail; the first lash after the evolution is drawn big),
## and pops a gold star on the zombies it hit (spec 11 §4.7).


func _part() -> StringName:
	return ProjectileLook.LASSO


func launch(from: Weapon, direction: Vector2) -> void:
	super(from, direction)
	dress(from)
	var lasso: LassoThrow = from.stats.lasso_throw
	var most: int = lasso.lash_pops if lasso != null else 0
	for i: int in mini(most, hit_spots.size()):
		sparkle_at(hit_spots[i])
