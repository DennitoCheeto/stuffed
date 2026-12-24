class_name BowlingButtonProjectile
extends ButtonProjectile
## One Bowling Buttons button (spec 11 §4.2): flies like a shotgun button; a zombie it hits and
## doesn't pop starts tumbling in the lane. When it is done flying it bounces onto the floor and
## lies there for a moment (`FloorButtonProjectile`, spec 11 §4.7). It finds the lane by node name,
## so it never refers to the weapon's class (script cycles leak resources).


func hurt(zombie: Zombie, amount: float, push: Vector2) -> void:
	super(zombie, amount, push)
	if zombie.dead or weapon == null:
		return
	var lane: BowlingLane = weapon.get_node_or_null(NodePath(BowlingLane.NAME)) as BowlingLane
	if lane != null:
		lane.tumble(zombie, push)


func advance(delta: float) -> bool:
	var flying: bool = super(delta)
	if not flying and weapon != null and weapon.stats.zombie_bowling != null:
		var lying: FloorButtonProjectile = (
			manager.spawn(FloorButtonProjectile) as FloorButtonProjectile
		)
		lying.drop(weapon, global_position, _direction, SPIN_SPEED)
	return flying
