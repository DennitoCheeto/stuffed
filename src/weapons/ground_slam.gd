class_name GroundSlam
extends Resource
## Bear Slam's ground slam (spec 10 §3): every few swats Böbö slams the floor, a ring that knocks
## the zombies in it down (a short stun) and hurts them all. Tune it in data/weapons/bear_slam.tres.

## Every this many-th attack is a slam (the swipe still happens too).
@export var every: int = 4
## Radius of the ring (grows with Big Spool), its damage and the stun.
@export var radius: float = 140.0
@export var damage: float = 40.0
@export var stun: float = 0.6
## Push away from Böbö, in pixels per second (like knockback).
@export var push: float = 160.0
## The ring: seconds it takes to spread out and fade, its colour (soft, never a danger colour).
@export var ring_seconds: float = 0.35
@export var ring_color: Color = Color(0.96, 0.86, 0.5, 0.8)
## Looks (spec 11 §4.7, honey). The paw prints on the floor: colour, how long, and how wide (from
## the middle, in pixels) under a swipe and under a slam.
@export var print_color: Color = Color(0.86, 0.66, 0.2, 0.6)
@export var print_seconds: float = 1.2
@export var swipe_print_radius: float = 24.0
@export var slam_print_radius: float = 70.0
