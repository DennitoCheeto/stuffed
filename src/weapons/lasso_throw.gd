class_name LassoThrow
extends Resource
## Lasso Lash's lasso (spec 11 §4.5): every few lashes the front lash ropes the toughest zombie in
## its arc (an elite first, never a boss), swings it once around the hero, hurting every zombie it
## passes, then flings it towards the hero's cursor, where the snipped thread hurts it. With no
## elite to rope, a boss in the arc takes the lash twice instead. Tune it in
## data/weapons/lasso_lash.tres.

## Every this many lashes (one attack = front + back lash) the front one ropes.
@export var every_lashes: int = 3
## Seconds for the one swing around the hero.
@export var swing_seconds: float = 0.5
## How far from the hero the roped zombie swings.
@export var swing_radius: float = 95.0
## What it does to each zombie it passes (once per swing), and how far past its body that counts.
@export var swing_damage: float = 20.0
@export var swing_push: float = 240.0
@export var swing_reach: float = 10.0
## Seconds the throw is in the air, and how far it can go at most.
@export var throw_seconds: float = 0.3
@export var throw_reach: float = 360.0
## Where it lands, the thread is snipped: this many times the lash's damage.
@export var snip_factor: float = 3.0
## Sounds (names in SfxBank).
@export var rope_sound: StringName = &"lasso_rope"
@export var snip_sound: StringName = &"lasso_snip"
## Looks (spec 11 §4.7, rope gold). The rope from the hero to the roped zombie and the loop around
## it (the zombie keeps its normal look: it is still a danger), and the swirl it leaves behind
## while it swings and flies (this many past spots).
@export var rope_color: Color = Color(0.88, 0.69, 0.25, 0.85)
@export var rope_width: float = 5.0
@export var loop_gap: float = 4.0
@export var swirl_spots: int = 12
@export var streak_color: Color = Color(0.95, 0.85, 0.5, 0.55)
## Each lash pops a star on at most this many of the zombies it hits.
@export var lash_pops: int = 5
## The snip where the thrown zombie lands: one big star and a ring of small ones flying out.
@export var snip_pop_radius: float = 48.0
@export var snip_stars: int = 7
@export var snip_star_radius: float = 18.0
@export var snip_star_speed: float = 170.0
@export var snip_seconds: float = 0.45
@export var snip_color: Color = Color(0.98, 0.93, 0.6, 0.75)
