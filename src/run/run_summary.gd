class_name RunSummary
extends RefCounted
## Sums a run up for the end screen and the run log (`Run.make_result`). It only reads the run.


static func of(run: Run, ending: String) -> RunResult:
	var everyone: Array[Player] = Players.all(run.get_tree())
	var first: Player = everyone[0]
	var result: RunResult = RunResult.new()
	result.won = run.goal_done
	result.ending = ending
	result.survived_seconds = run.elapsed
	result.endless_seconds = run.endless_seconds()
	result.level = first.progress.level
	result.kills = run.enemies.kills
	result.weapons = run.enemies.tally.to_list()
	result.total_damage = run.enemies.tally.total_damage
	result.killed_by = first.last_hit_by if first.is_dead() else ""
	result.upgrades = first.picked_upgrades
	result.player_count = everyone.size()
	result.heroes = _heroes_played(everyone, false)
	result.hero_names = _heroes_played(everyone, true)
	result.items = _items_of(everyone)
	result.seed_value = run.seed_value
	result.evolutions = run.evolution_log.duplicate(true)
	result.rerolls_used = first.card_controls.rerolls_used
	result.skips_used = first.card_controls.skips_used
	result.banishes_used = first.card_controls.banishes_used
	result.mini_boss_defeated_at = run.mini_boss_defeated_at
	result.boss_defeated_at = run.boss_defeated_at
	result.floor_pickups = run.floor_pickup_log.duplicate(true)
	result.materials_collected = run.haul.materials.duplicate()
	result.rescue = run.rescue_log.duplicate()
	result.gift_boxes_opened = run.gift_boxes_opened
	result.longest_unhurt_seconds = run.unhurt.longest_at(run.elapsed, _standing(everyone))
	result.lowest_health_at_goal = run.lowest_health_at_goal
	result.tricks = run.perks.trick_ids()
	result.trick_moments = run.tricks.moments.duplicate(true)
	run.patterns.fill_result(result)
	for player: Player in everyone:
		for weapon: Weapon in player.weapons():
			result.weapon_titles[String(weapon.stats.id)] = weapon.stats.run_title
	for weapon: UpgradeDef in run.perks.open_weapons(run.upgrade_pool):
		result.unlocked_weapons.append(String(weapon.id))
	return result


## The hero id (or `names`: display name) of every player, by player index.
static func _heroes_played(everyone: Array[Player], names: bool) -> PackedStringArray:
	var ids: PackedStringArray = []
	ids.resize(everyone.size())
	for player: Player in everyone:
		if player.player_index < ids.size():
			var hero: HeroStats = player.stats
			ids[player.player_index] = hero.display_name if names else String(hero.id)
	return ids


## Indexes of the heroes still standing.
static func _standing(everyone: Array[Player]) -> Array[int]:
	var standing: Array[int] = []
	for player: Player in everyone:
		if not player.is_dead():
			standing.append(player.player_index)
	return standing


## Every player's items with their levels (end screen tags).
static func _items_of(everyone: Array[Player]) -> Array[Dictionary]:
	var items: Array[Dictionary] = []
	for player: Player in everyone:
		for item: UpgradeDef in player.items:
			var entry: Dictionary = {"id": String(item.id), "name": item.display_name}
			entry["level"] = player.item_levels.get(item.id, 0)
			entry["player"] = player.player_index
			items.append(entry)
	return items
