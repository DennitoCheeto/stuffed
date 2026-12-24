class_name HopscotchHops
extends Resource
## Hopscotch Mortar's hops (spec 11 §4.4): after landing, each thimble hops onward in the direction
## it was flying (away from the hero), every landing a full blast, the last one bigger. Tune it in
## data/weapons/hopscotch_mortar.tres.

## Hops after the first landing.
@export var hops: int = 2
## Pixels per hop.
@export var hop_distance: float = 110.0
## Seconds one hop is in the air (the ring on the floor shows where it comes down).
@export var hop_seconds: float = 0.35
## The last landing's blast is this many times bigger.
@export var last_blast_scale: float = 1.3
## Looks (spec 11 §4.7, chalk mint). The chalk square each landing leaves: how long, what colour,
## and its side as a share of the blast radius.
@export var square_seconds: float = 1.2
@export var square_share: float = 1.1
@export var chalk_color: Color = Color(0.22, 0.68, 0.52, 0.85)
## The stars of the last landing.
@export var stars: int = 6
@export var star_color: Color = Color(0.7, 0.96, 0.83, 0.7)
@export var star_radius: float = 15.0
@export var star_seconds: float = 0.4
@export var star_speed: float = 150.0
