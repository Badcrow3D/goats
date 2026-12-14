extends Sprite2D

signal destroyed(at: Vector2)
signal shot_requested(origin: Vector2, direction: Vector2)

const LevelItem := preload("res://goats/level_item.gd")
const GoatHurtbox := preload("res://goats/goat_hurtbox.gd")
const MAX_HEALTH := 35
const LAUNCH_ANGLE := deg_to_rad(55.0)
const GRAVITY := 400.0
const FRAME_SECONDS := 0.08
const BURST_SIZE := 8
const MAX_AMMO := 32
const SHOT_INTERVAL := 0.1
const COOLDOWN_SECONDS := 5.0

@onready var hurtbox: LevelItem = $Area2D
@onready var _vision: CollisionPolygon2D = $Vision/CollisionPolygon2D
@onready var _muzzle: Marker2D = $Muzzle

var health := MAX_HEALTH
var is_flying := false
var _terrain_view: TerrainView
var _velocity: Vector2
var _gravity: Vector2
var _foot_offset: Vector2
var _vision_shapes: Array[ConvexPolygonShape2D] = []
var _previous_goat_positions: Dictionary[GoatHurtbox, Vector2] = {}
var _target: GoatHurtbox
var _last_aim_direction := Vector2.ZERO
var _ammo := MAX_AMMO
var _shots_left := 0
var _shot_delay := 0.0
var _cooldown := 0.0


func _ready() -> void:
	set_physics_process(false)


func launch(pose: Transform2D, landing_target: Vector2) -> void:
	_terrain_view = get_parent() as TerrainView
	global_transform = pose
	frame = 0
	var bounds := get_rect()
	var foot := Vector2(bounds.get_center().x, bounds.end.y)
	var displacement := landing_target - to_global(foot)
	var upward_travel := absf(displacement.x) * tan(LAUNCH_ANGLE)
	# Solve for the flight time at this angle using the goat's foot height.
	var flight_time := sqrt(2.0 * (displacement.y + upward_travel) / GRAVITY)
	var launch_velocity := Vector2(displacement.x, -upward_travel) / flight_time
	var world_to_terrain := _terrain_view.global_transform.affine_inverse()
	_velocity = world_to_terrain.basis_xform(launch_velocity)
	_gravity = world_to_terrain.basis_xform(Vector2.DOWN * GRAVITY)
	_foot_offset = transform.basis_xform(foot)
	hurtbox.collision_layer = LevelItem.COLLISION_MASK
	hurtbox.add_to_group(&"level_items")
	is_flying = true
	set_physics_process(true)


func take_damage(amount: int) -> void:
	if amount <= 0 or is_queued_for_deletion():
		return
	health = maxi(0, health - amount)
	if health == 0:
		set_physics_process(false)
		hurtbox.collision_layer = 0
		hide()
		queue_free()
		destroyed.emit(global_position)


func is_resolving_shots() -> bool:
	return is_flying or _shots_left > 0


func _physics_process(delta: float) -> void:
	if not is_flying:
		_step_vision(delta)
		return
	var motion := (_velocity + _gravity * (delta * 0.5)) * delta
	_velocity += _gravity * delta
	var foot := position + _foot_offset
	var terrain := _terrain_view.terrain
	if motion.y > 0.0:
		# Check a downward ray at the center of the base as it crosses each terrain column.
		var steps := maxi(1, ceili(absf(motion.x)))
		var step := motion / steps
		for i in steps:
			var next_foot := foot + step
			var x := floori(next_foot.x)
			for y in range(floori(foot.y), floori(next_foot.y) + 1):
				if terrain.is_solid(x, y):
					position = Vector2(next_foot.x, y) - _foot_offset
					_deploy()
					return
			foot = next_foot
	position += motion
	if position.y - _foot_offset.y >= terrain.height or (
		(_velocity.x < 0.0 and position.x < 0.0)
		or (_velocity.x > 0.0 and position.x >= terrain.width)
	):
		queue_free()


func _deploy() -> void:
	is_flying = false
	for points in Geometry2D.decompose_polygon_in_convex(_vision.polygon):
		var shape := ConvexPolygonShape2D.new()
		shape.points = points
		_vision_shapes.append(shape)
	# Start with the goats' current positions so deployment itself never triggers a shot.
	_sample_movement(false)
	var animation := create_tween()
	for next_frame in range(1, hframes * vframes):
		animation.tween_interval(FRAME_SECONDS)
		animation.tween_callback(set_frame.bind(next_frame))


func _step_vision(delta: float) -> void:
	if _ammo == 0:
		return
	_cooldown = maxf(0.0, _cooldown - delta)
	var candidate := _sample_movement(_shots_left == 0 and is_zero_approx(_cooldown))
	if _shots_left == 0:
		if candidate == null:
			return
		_target = candidate
		_shots_left = mini(BURST_SIZE, _ammo)
		_shot_delay = 0.0
	else:
		_shot_delay -= delta
	if is_instance_valid(_target):
		if _previous_goat_positions.has(_target) and _sees(_target):
			_last_aim_direction = _muzzle.global_position.direction_to(_target.collider.global_position)
		else:
			_target = null
	if _shot_delay <= 0.0 or is_zero_approx(_shot_delay):
		_fire_round()


func _sample_movement(can_acquire: bool) -> GoatHurtbox:
	var positions: Dictionary[GoatHurtbox, Vector2] = {}
	var candidate: GoatHurtbox = null
	for goat: GoatHurtbox in get_tree().get_nodes_in_group(&"goat_hurtboxes"):
		if goat.is_queued_for_deletion() or goat.get_parent().is_queued_for_deletion() or goat.get_parent().health <= 0:
			continue
		var at := goat.global_position
		positions[goat] = at
		if can_acquire and candidate == null and _previous_goat_positions.has(goat):
			if at.distance_squared_to(_previous_goat_positions[goat]) > 0.000001 and _sees(goat):
				candidate = goat
	_previous_goat_positions = positions
	return candidate


func _sees(goat: GoatHurtbox) -> bool:
	# Use the live transforms so movement and cone exits are detected in the same tick.
	for shape in _vision_shapes:
		if shape.collide(_vision.global_transform, goat.collider.shape, goat.collider.global_transform):
			return true
	return false


func _fire_round() -> void:
	_ammo -= 1
	shot_requested.emit(_muzzle.global_position, _last_aim_direction)
	_shots_left -= 1
	if _shots_left == 0:
		_target = null
		_cooldown = COOLDOWN_SECONDS
	else:
		_shot_delay += SHOT_INTERVAL
