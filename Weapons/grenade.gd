extends "res://Weapons/projectile.gd"

const BOUNCE_RESTITUTION := 0.55
const MIN_FUSE_SECONDS := 1
const MAX_FUSE_SECONDS := 5
const DEFAULT_FUSE_SECONDS := 3

var ground_response: Callable

@onready var collider: CollisionShape2D = $Area2D/CollisionShape2D
@export_range(1, 5) var fuse_seconds := DEFAULT_FUSE_SECONDS
@onready var time_remaining := float(clampi(fuse_seconds, MIN_FUSE_SECONDS, MAX_FUSE_SECONDS))


var contact_query := PhysicsShapeQueryParameters2D.new()


func _ready() -> void:
	contact_query.shape = collider.shape
	contact_query.collision_mask = GoatHurtbox.COLLISION_MASK | LevelItem.COLLISION_MASK
	contact_query.collide_with_bodies = false
	contact_query.collide_with_areas = true
	if is_instance_valid(shooter_hurtbox):
		contact_query.exclude = [shooter_hurtbox.get_rid()]


func _physics_process(delta: float) -> void:
	var flight_time := minf(delta, time_remaining)
	velocity.y += gravity * flight_time
	var travel_pixels := velocity * flight_time / terrain_pixel_size
	var steps := maxi(1, ceili(travel_pixels.length()))
	var step_time := flight_time / steps
	for step in steps:
		var start := collider.global_position
		var next_y := position + Vector2.DOWN * velocity.y * step_time
		if _blocked(next_y):
			if velocity.y > 0.0 and ground_response.is_valid():
				velocity = ground_response.call(velocity, _footprint(position))
			else:
				velocity.y = 0.0
		else:
			position.y = next_y.y

		var next_x := position + Vector2.RIGHT * velocity.x * step_time
		if _blocked(next_x):
			velocity.x *= -BOUNCE_RESTITUTION
		else:
			position.x = next_x.x
		_update_shooter_exclusion(start)

	if is_out_of_bounds():
		queue_free()
		return
	time_remaining -= flight_time
	if time_remaining <= 0.0:
		exploded_at.emit(Vector2i(position.floor()), null, velocity.normalized())
		impacted.emit()
		queue_free()


func _update_shooter_exclusion(start: Vector2) -> void:
	if not is_instance_valid(shooter_hurtbox):
		return
	var shooter_shape := shooter_hurtbox.collider
	var end := collider.global_position
	# Even a clear muzzle can start a shot that passes through the shooter.
	if end.distance_squared_to(shooter_shape.global_position) <= start.distance_squared_to(shooter_shape.global_position):
		return
	if collider.shape.collide(collider.global_transform, shooter_shape.shape, shooter_shape.global_transform):
		return
	contact_query.exclude = []
	shooter_hurtbox = null


func _footprint(at: Vector2) -> Rect2i:
	# The bounce normal uses the bounding footprint in terrain pixels.
	var bounds := (global_transform.affine_inverse() * collider.global_transform) * collider.shape.get_rect()
	var shift := at
	var start := Vector2i(((bounds.position + shift) / terrain_pixel_size).floor())
	var end := Vector2i(((bounds.end + shift) / terrain_pixel_size).ceil())
	return Rect2i(start, end - start)


func _terrain_blocks(at: Vector2) -> bool:
	var rect := _footprint(at)
	if terrain.rect_is_free(rect.position.x, rect.position.y, rect.size.x, rect.size.y):
		return false

	var center := at + to_local(collider.global_position)
	var radius := (collider.shape as CircleShape2D).radius
	for y in range(rect.position.y, rect.end.y):
		for x in range(rect.position.x, rect.end.x):
			if not terrain.is_solid(x, y):
				continue
			# Measure in arena units so scaled terrain pixels have the correct size.
			var pixel_min := Vector2(x, y) * terrain_pixel_size
			var closest := center.clamp(pixel_min, pixel_min + terrain_pixel_size)
			if center.distance_squared_to(closest) < radius * radius:
				return true
	return false


func _blocked(at: Vector2) -> bool:
	if terrain and _terrain_blocks(at):
		return true
	var pose := collider.global_transform
	pose.origin += get_parent().to_global(at) - global_position
	contact_query.transform = pose
	return not get_world_2d().direct_space_state.intersect_shape(contact_query, 1).is_empty()
