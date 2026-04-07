extends Node

# The Chronos effect (Time manipulation from Katana Zero)
const SLOW_TIME_SCALE = 0.3
const NORMAL_TIME_SCALE = 1.0

var chronos_active = false
var max_chronos_energy = 100.0
var current_chronos_energy = 100.0
const DRAIN_RATE = 20.0
const RECHARGE_RATE = 10.0

func _process(delta):
	if Input.is_action_just_pressed("chronos"):
		_toggle_chronos()
	
	if chronos_active:
		# delta is affected by Engine.time_scale, so we multiply by (1.0/Engine.time_scale) 
		# for real-time unscaled energy drain calculating
		current_chronos_energy -= DRAIN_RATE * delta * (1.0/Engine.time_scale)
		if current_chronos_energy <= 0:
			_stop_chronos()
	else:
		current_chronos_energy = min(max_chronos_energy, current_chronos_energy + RECHARGE_RATE * delta)

func _toggle_chronos():
	if chronos_active:
		_stop_chronos()
	elif current_chronos_energy > 10:
		_start_chronos()

func _start_chronos():
	Engine.time_scale = SLOW_TIME_SCALE
	chronos_active = true
	# ToDO: Add screen shader (VHS effect, chromab erration), pitch down audio bus

func _stop_chronos():
	Engine.time_scale = NORMAL_TIME_SCALE
	chronos_active = false
