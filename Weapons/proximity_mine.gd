extends "res://goats/level_item.gd"

const LevelItem := preload("res://goats/level_item.gd")
const TRIGGER_RADIUS_RATIO := 0.75
const LAUNCH_ACTIVATION_DELAY := 4.0
const BOUNCE_RESTITUTION := 0.4
const GROUND_BOUNCE_DRAG := 0.6
const GROUND_DECELERATION := 300.0
const MIN_BOUNCE_SPEED := 20.0
const FRAME_SECONDS := 0.08
const PEAK_DAMAGE := 35
enum Row { IDLE, ARMED, RIGHT, LEFT, ARMED_RIGHT, ARMED_LEFT }

@onready var sprite: Sprite2D = $Sprite2D

var fuse_duration := 0.0
var fuse_elapsed := 0.0
var velocity := Vector2.ZERO
var animation_elapsed := 0.0
var get_blast_radius: Callable
var solid_items: Array[LevelItem] = []
var _activation_time_remaining := 0.0


func launch(initial_velocity: Vector2) -> void:
	velocity = initial_velocity
	_activation_time_remaining = LAUNCH_ACTIVATION_DELAY


func apply_damage(amount: int, hit_direction := Vector2.ZERO) -> void:
	if amount > 0:
		var speed := 30.0 + 3.0 * amount
		velocity = Vector2(hit_direction.normalized().x * speed, -speed)


func is_resolving() -> bool:
	return _activation_time_remaining > 0.0 or fuse_duration > 0.0 or not velocity.is_zero_approx()


func _physics_process(delta: float) -> void:
	if terrain_view == null or is_queued_for_deletion():
		return
	_move_mine(delta)
	_activation_time_remaining = maxf(0.0, _activation_time_remaining - delta)
	if is_zero_approx(_activation_time_remaining) and fuse_duration == 0.0 and _goat_in_range():
		fuse_duration = randi_range(1, 12) * 0.25
	if fuse_duration > 0.0:
		fuse_elapsed += delta
		if fuse_elapsed >= fuse_duration:
			queue_free()
			exploded.emit(global_position, PEAK_DAMAGE)
			return
	_update_animation(delta)


func _update_animation(delta: float) -> void:
	var armed := fuse_duration > 0.0
	var row := Row.ARMED if armed else Row.IDLE
	if velocity.x > 0.0:
		row = Row.ARMED_RIGHT if armed else Row.RIGHT
	elif velocity.x < 0.0:
		row = Row.ARMED_LEFT if armed else Row.LEFT
	if row != sprite.frame_coords.y or row == Row.IDLE:
		animation_elapsed = 0.0
	else:
		animation_elapsed += delta
	sprite.frame_coords = Vector2i(floori(animation_elapsed / FRAME_SECONDS) % sprite.hframes, row)


func _goat_in_range() -> bool:
	var trigger_radius := int(get_blast_radius.call()) * TRIGGER_RADIUS_RATIO
	for hurtbox in get_tree().get_nodes_in_group(&"goat_hurtboxes"):
		if hurtbox.get_parent().health <= 0:
			continue
		var shape_node: CollisionShape2D = hurtbox.collider
		var bounds := shape_node.shape.get_rect()
		var nearest := shape_node.to_local(global_position).clamp(bounds.position, bounds.end)
		var offset := terrain_view.to_local(shape_node.to_global(nearest)) - terrain_view.to_local(global_position)
		if offset.length_squared() <= trigger_radius * trigger_radius:
			return true
	return false


func _move_mine(delta: float) -> void:
	velocity.y += FALL_GRAVITY * delta
	var bounds := collision_bounds_in(terrain_view)
	var start := bounds.position
	var pixel_scale := terrain_view.global_scale
	var travel := velocity * delta / pixel_scale
	var steps := maxi(1, ceili(maxf(absf(travel.x), absf(travel.y))))
	var step_scale := Vector2(delta, delta) / (pixel_scale * steps)
	var item_bounds: Array[Rect2] = []
	for item in solid_items:
		if not item.is_queued_for_deletion():
			item_bounds.append(item.collision_bounds_in(terrain_view))

	for step in steps:
		var motion_y := Vector2(0.0, velocity.y * step_scale.y)
		if _motion_is_blocked(bounds, motion_y, item_bounds):
			if velocity.y > 0.0:
				if velocity.y >= MIN_BOUNCE_SPEED:
					velocity.x *= GROUND_BOUNCE_DRAG
				else:
					velocity.x = move_toward(velocity.x, 0.0, GROUND_DECELERATION * delta)
			velocity.y = _bounce_speed(velocity.y)
		else:
			bounds.position += motion_y

		var motion_x := Vector2(velocity.x * step_scale.x, 0.0)
		if _motion_is_blocked(bounds, motion_x, item_bounds):
			velocity.x = _bounce_speed(velocity.x)
		else:
			bounds.position += motion_x

	global_position = terrain_view.to_global(terrain_view.to_local(global_position) + bounds.position - start)
	if bounds.position.y >= terrain_view.terrain.height and fuse_duration == 0.0:
		queue_free()


func _bounce_speed(speed: float) -> float:
	return -speed * BOUNCE_RESTITUTION if absf(speed) >= MIN_BOUNCE_SPEED else 0.0


func _motion_is_blocked(bounds: Rect2, motion: Vector2, item_bounds: Array[Rect2]) -> bool:
	if motion == Vector2.ZERO:
		return false
	var next := Rect2(bounds.position + motion, bounds.size)
	# Only test newly covered terrain pixels so a mine can leave an overlap created by dirt or at the muzzle.
	var start := Vector2i(next.position.floor())
	var end := Vector2i(next.end.ceil())
	if motion.x > 0.0:
		start.x = ceili(bounds.end.x)
	elif motion.x < 0.0:
		end.x = floori(bounds.position.x)
	elif motion.y > 0.0:
		start.y = ceili(bounds.end.y)
	else:
		end.y = floori(bounds.position.y)
	var size := end - start
	if size.x > 0 and size.y > 0 and not terrain_view.terrain.rect_is_free(start.x, start.y, size.x, size.y):
		return true

	for item in item_bounds:
		if next.intersects(item) and (
			not bounds.intersects(item) or motion.dot(item.get_center() - bounds.get_center()) > 0.0
		):
			return true
	return false
