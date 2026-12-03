class_name MusicLayer
extends Resource
## One instrument part of a `MusicTrack` (spec 10 §4.1): which instrument, a step pattern and when
## it joins in. The pattern has 16 steps per bar (sixteenth notes); longer patterns cover more
## bars and repeat. Step characters: "." rest; drums: "x" hit, "X" accented hit; bass: "x" the
## bar's root, "0"-"7" a chord tone; chords: "x" the whole chord; lead and bell: "x" / "0"-"7" a
## chord tone (0 root, 1 third, 2 fifth, 3 octave, 4-7 the same an octave up). A `scale` layer
## reads "0"-"9" and "a"-"e" as steps of the track's key instead (0 the key note, 7 an octave up),
## so it can play a real tune. "-" holds the note before it one step longer.

## New instruments go at the end: the .tres files store the number.
enum Instrument { KICK, SNARE, HAT, BASS, CHORDS, LEAD, BELL, PULSE, CLAP }

@export var instrument: Instrument = Instrument.LEAD
@export var steps: String = "x..............."
## Semitones up (or down) from the bar's root, which sits around middle C. For a `scale` layer:
## from the track's key note.
@export var octave: int = 0
@export_range(0.0, 1.0) var volume: float = 0.5
## Intensity level at which this layer plays (0 = always, 1 = second level, 2 = full).
@export_range(0, 2) var level: int = 0
## Digits are steps of the track's key (a tune), not chord tones of the bar.
@export var scale: bool = false


## The pattern character at step `step` of the whole track ("." past a short pattern's end).
func step_char(step: int) -> String:
	if steps.is_empty():
		return "."
	return steps[step % steps.length()]


## How many steps after `step` hold its note (the "-" characters right after it).
func held_steps(step: int) -> int:
	var held: int = 0
	while held < steps.length() - 1 and step_char(step + held + 1) == "-":
		held += 1
	return held


func is_drum() -> bool:
	return instrument in [Instrument.KICK, Instrument.SNARE, Instrument.HAT, Instrument.CLAP]
