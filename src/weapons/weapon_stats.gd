class_name WeaponStats
extends Resource
## One weapon and its levels. Tune it in data/weapons/*.tres, not in code.

## Stable name for upgrades, saves and the run log.
@export var id: StringName = &""
@export var display_name: String = "Weapon"
## Its run title when it did most of the damage (spec 04 §4.2), e.g. "Mortar Maniac".
@export var run_title: String = ""
## The script that makes the weapon work (a Weapon subclass).
@export var behaviour: Script
## Push given to zombies it hits, in pixels per second.
@export var knockback: float = 120.0
## Radius of the projectile's hit area, in pixels.
@export var hit_radius: float = 14.0
## Seconds before one lasting shot (an orbiting needle) can hurt the same zombie again.
@export var hit_interval: float = 0.5
## For evolved weapons: the id of the weapon it evolved from ("" otherwise).
@export var evolved_from: StringName = &""
## Lingering areas (Yarn Bomb's sticky yarn): zombies inside move this much slower (0.5 = half
## speed) ...
@export var slow: float = 0.0
## Hits that slow (Snowball Toss): how long the slow lasts, in seconds.
@export var slow_seconds: float = 0.0
## ... and take this much damage every `hit_interval`.
@export var linger_damage: float = 0.0
## Evolved weapons: how their shots look (null = the normal look).
@export var shot_look: ShotLook
## Sound of one attack (a name in SfxBank) and its pitch (1 = as made).
@export var sound: StringName = &""
@export var sound_pitch: float = 1.0
## At least this many seconds between two of its sounds (0 = every attack). For weapons that
## attack very often, like the Stuffing Cloud, so they don't get tiring.
@export var sound_gap: float = 0.0
## Pins and buttons (Sewing Pin Sniper, Pincushion Volley, Button Shotgun): the Pin Cushion Hat
## (spec 09 §3) makes their shots pierce more zombies.
@export var pins: bool = false
## Evolved weapons: their own sting, played once per run at the evolution moment (spec 10 §3).
@export var sting: StringName = &""
## Banana Split only: the slippery peels its split peels leave (spec 10 §3; null = none).
@export var peel_trail: PeelTrail
## Sewing Storm only: the threads that yank hit zombies back in (spec 10 §3; null = none).
@export var stitch_up: StitchUp
## Pincushion Volley only: pins fired from zombies its pins kill (spec 10 §3; null = none).
@export var chain_pins: ChainPins
## Yarn Bomb only: the web yanks its zombies together and pops (spec 10 §3; null = none).
@export var yarn_tangle: YarnTangle
## Snow Day only: the snowmen its snowballs build (spec 10 §3; null = none).
@export var snowmen: Snowmen
## Bear Slam only: the ground slam every few swats (spec 10 §3; null = none).
@export var ground_slam: GroundSlam
## Cat's Cradle only: the threads its ball leaves between bounces (spec 11 §4.1; null = none).
@export var yarn_cradle: YarnCradle
## Bowling Buttons only: hit zombies tumble and knock over others (spec 11 §4.2; null = none).
@export var zombie_bowling: ZombieBowling
## Comfy Cloud only: its fluff trail and the mend (spec 11 §4.3; null = none).
@export var comfy_fluff: ComfyFluff
## Comfy Cloud only: its aura look and the comfy wave (spec 11 §4.3b; null = none).
@export var comfy_aura: ComfyAura
## Hopscotch Mortar only: its thimbles hop onward after landing (spec 11 §4.4; null = none).
@export var hopscotch: HopscotchHops
## Lasso Lash only: it ropes, swings and throws a zombie (spec 11 §4.5; null = none).
@export var lasso_throw: LassoThrow
## Unzipper only: its beam splits, sweeps open and snaps shut (spec 11 §4.6; null = none).
@export var zipper_sweep: ZipperSweep
## Level 1 first.
@export var levels: Array[WeaponLevel] = []


func max_level() -> int:
	return levels.size()


## The numbers for `level` (1-based, clamped to the existing levels).
func at_level(level: int) -> WeaponLevel:
	return levels[clampi(level, 1, levels.size()) - 1]
