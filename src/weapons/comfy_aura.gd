class_name ComfyAura
extends Resource
## Comfy Cloud v2 (spec 11 §4.3b, #398): the cloud's own aura look (a turning sewn seam, fluff tufts
## circling its edge, a gentle breath) and the comfy wave: every few seconds a ring of fluff rolls
## out from the hero, hitting each zombie it passes once and pushing it back (bosses are never
## pushed). Tune it in data/weapons/comfy_cloud.tres.

## A wave every this many seconds.
@export var wave_every: float = 2.5
## The wave rolls out to this share of the cloud's radius (1.4 × 180 = 252 px)...
@export var wave_reach: float = 1.4
## ...in this many seconds.
@export var wave_seconds: float = 0.35
## Damage to each zombie the wave passes (once per wave), and how hard it is pushed back.
@export var wave_damage: float = 20.0
@export var wave_push: float = 160.0
## The soft "whoomph" of each wave (quieter than zombie sounds).
@export var wave_sound: StringName = &"comfy_wave"
## The wave's look: a soft fluff band with tufts riding on it, fading as it rolls out.
@export var wave_color: Color = Color(0.96, 0.92, 0.83, 0.55)
@export var wave_width: float = 10.0
@export var wave_tufts: int = 12
@export var wave_tuft_size: float = 14.0
## The breath: the aura swells by this share and back, once every `breath_seconds`.
@export var breath_swell: float = 0.05
@export var breath_seconds: float = 1.0
## The sewn dashed seam around the aura's edge: how many dashes, how thick, its colour and how
## fast it turns (radians per second).
@export var seam_dashes: int = 32
@export var seam_width: float = 3.0
@export var seam_color: Color = Color(0.86, 0.78, 0.62, 0.7)
@export var seam_turn: float = 0.25
## The fluff tufts circling just inside the edge: how many, how big (radius, px), how fast they
## circle (radians per second, the other way from the seam).
@export var tufts: int = 6
@export var tuft_size: float = 16.0
@export var tuft_turn: float = -0.6
@export var tuft_opacity: float = 0.6
