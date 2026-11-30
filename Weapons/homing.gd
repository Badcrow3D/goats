extends "res://Weapons/missile.gd"

const GUIDANCE_DELAY := 1.0
const TURN_DURATION := 0.25

var target: Vector2
var bounds: Rect2
var guided_speed: float
var flight_time := 0.0
var turn_duration := TURN_DURATION


func _physics_process(delta: float) -> void:
	super(delta)
	if not bounds.has_point(position):
		queue_free()


func _update_velocity(delta: float) -> void:
	var elapsed := flight_time
	flight_time += delta
	var ballistic_time := clampf(GUIDANCE_DELAY - elapsed, 0.0, delta)
	if ballistic_time > 0.0:
		super(ballistic_time)
	if flight_time <= GUIDANCE_DELAY:
		return

	if elapsed <= GUIDANCE_DELAY:
		var peak_speed := maxf(velocity.length(), guided_speed)
		if peak_speed > 0.0:
			# Finish turning before a nearby target can pass behind the missile.
			var time_to_target := position.distance_to(target) / peak_speed
			turn_duration = minf(TURN_DURATION, maxf(flight_time - GUIDANCE_DELAY, time_to_target * 0.5))

	var start := clampf((elapsed - GUIDANCE_DELAY) / turn_duration, 0.0, 1.0)
	if start >= 1.0:
		return
	var end := clampf((flight_time - GUIDANCE_DELAY) / turn_duration, 0.0, 1.0)
	# Apply this tick's share of the quadratic ramp to the remaining speed and angle.
	var fraction := (end * end - start * start) / (1.0 - start * start)
	var toward_target := position.direction_to(target)
	var heading := toward_target if velocity.is_zero_approx() else velocity.normalized()
	if not toward_target.is_zero_approx():
		heading = heading.rotated(heading.angle_to(toward_target) * fraction)
	velocity = heading * lerpf(velocity.length(), guided_speed, fraction)
