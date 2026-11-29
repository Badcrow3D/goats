extends "res://goats/missile.gd"

const GUIDANCE_DELAY := 1.0
const TURN_DURATION := 0.25

var target: Vector2
var bounds: Rect2
var guided_speed: float
var flight_time := 0.0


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
	if flight_time <= GUIDANCE_DELAY or elapsed >= GUIDANCE_DELAY + TURN_DURATION:
		return

	var start := clampf((elapsed - GUIDANCE_DELAY) / TURN_DURATION, 0.0, 1.0)
	var end := clampf((flight_time - GUIDANCE_DELAY) / TURN_DURATION, 0.0, 1.0)
	# Apply this tick's share of the quadratic ramp to the remaining speed and angle.
	var fraction := (end * end - start * start) / (1.0 - start * start)
	var toward_target := position.direction_to(target)
	var heading := toward_target if velocity.is_zero_approx() else velocity.normalized()
	if not toward_target.is_zero_approx():
		heading = heading.rotated(heading.angle_to(toward_target) * fraction)
	velocity = heading * lerpf(velocity.length(), guided_speed, fraction)
