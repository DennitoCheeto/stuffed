extends "res://tests/scenarios/run_scenario.gd"
## Setup for the night siege's scenario files: every test in them runs with the switch on.


func before_each() -> void:
	switch_siege_on()
	await super()
