extends Sprite2D

signal deposited(grains: Dictionary[Vector2i, Color])

const BOUNCE_RESTITUTION := 0.275
const LevelItem := preload("res://goats/level_item.gd")

@export var bounce_off_walls := false

var terrain_view: TerrainView
var solid_items: Array[LevelItem] = []
var gravity: float
var wind_acceleration := 0.0
var max_spread_time: float
var max_diagonal_steps: int
var velocity := Vector2.ZERO
var grains: Dictionary[Vector2i, Color] = {}
var sideways_steps: Dictionary[Vector2i, int] = {}
var impact_x: int
var settle_elapsed := 0.0
var scan_left_to_right := true

func _ready() -> void:
	set_process(false)

func _physics_process(delta: float) -> void:
	velocity.x += wind_acceleration * delta
	velocity.y += gravity * delta
	var motion := velocity * delta
	var steps := maxi(1, ceili(motion.length()))
	if bounce_off_walls:
		_move_bouncing(delta / steps, steps)
	else:
		_move_direct(motion, steps)
	if texture == null:
		return

	var terrain := terrain_view.terrain
	var half_width := texture.get_width() * 0.5
	if (
		position.y - texture.get_height() * 0.5 >= terrain.height
		or (velocity.x < 0.0 and position.x + half_width <= 0.0)
		or (velocity.x > 0.0 and position.x - half_width >= terrain.width)
	):
		queue_free()

func _move_direct(motion: Vector2, steps: int) -> void:
	var terrain := terrain_view.terrain
	# Sample the center at most one terrain pixel apart, as with missiles.
	for step in range(steps + 1):
		var pixel := Vector2i((position + motion * (float(step) / steps)).floor())
		if terrain.is_solid(pixel.x, pixel.y):
			_begin_settling(pixel)
			return
	position += motion

func _move_bouncing(step_time: float, steps: int) -> void:
	var terrain := terrain_view.terrain
	var item_bounds: Array[Rect2] = []
	for item in solid_items:
		if not item.is_queued_for_deletion():
			item_bounds.append(item.collision_bounds_in(terrain_view))

	# Test each axis from open air so a descending wall hit can't count as ground.
	for step in steps:
		var next_y := position + Vector2(0.0, velocity.y * step_time)
		var vertical_pixel := Vector2i(next_y.floor())
		if terrain.is_solid(vertical_pixel.x, vertical_pixel.y):
			if velocity.y > 0.0:
				_begin_settling(vertical_pixel)
				return
			velocity.y *= -BOUNCE_RESTITUTION
		elif _enters_item(next_y, item_bounds):
			velocity.y *= -BOUNCE_RESTITUTION
		else:
			position = next_y

		var next_x := position + Vector2(velocity.x * step_time, 0.0)
		if terrain.is_solid(floori(next_x.x), floori(next_x.y)) or _enters_item(next_x, item_bounds):
			velocity.x *= -BOUNCE_RESTITUTION
		else:
			position = next_x

func _enters_item(at: Vector2, item_bounds: Array[Rect2]) -> bool:
	for bounds in item_bounds:
		if bounds.has_point(at) and not bounds.has_point(position):
			return true
	return false

func _begin_settling(center: Vector2i) -> void:
	var stamp := texture.get_image()
	@warning_ignore("integer_division")
	var top_left := center - stamp.get_size() / 2
	var terrain := terrain_view.terrain
	for y in stamp.get_height():
		for x in stamp.get_width():
			var pixel := top_left + Vector2i(x, y)
			var color := stamp.get_pixel(x, y)
			if color.a > 0.0 and pixel.x >= 0 and pixel.x < terrain.width and pixel.y < terrain.height:
				grains[pixel] = color
	impact_x = center.x
	position = Vector2.ZERO
	texture = null
	show_behind_parent = true
	set_physics_process(false)
	set_process(true)
	queue_redraw()

func _process(delta: float) -> void:
	var first_frame := settle_elapsed == 0.0
	settle_elapsed += delta
	if first_frame:
		return
	# Give each grain at most one move per frame, starting with the bottom layer.
	var can_spread := settle_elapsed < max_spread_time
	var pixels := grains.keys()
	pixels.sort_custom(_settle_order)
	var terrain := terrain_view.terrain
	var blocked: Array[Vector2i] = []
	var moved := false
	for pixel: Vector2i in pixels:
		if terrain.is_solid(pixel.x, pixel.y):
			continue
		var target := pixel + Vector2i.DOWN
		if _cell_is_free(target):
			_move_grain(pixel, target)
			moved = true
		elif can_spread and sideways_steps.get(pixel, 0) < max_diagonal_steps:
			blocked.append(pixel)
	# Falling grains get first claim on each cell before sideways spreading.
	for pixel in blocked:
		var target := pixel + Vector2i.DOWN
		if _cell_is_free(target):
			continue # The grain below moved diagonally. Fall on the next pass.
		var outward := -1 if pixel.x < impact_x else 1
		target.x += outward
		if not _cell_is_free(target):
			target.x -= 2 * outward
			if not _cell_is_free(target):
				continue
		_move_grain(pixel, target)
		moved = true
	scan_left_to_right = not scan_left_to_right
	if not moved:
		terrain_view.deposit(grains)
		deposited.emit(grains)
		queue_free()
	elif moved:
		queue_redraw()

func _move_grain(from: Vector2i, to: Vector2i) -> void:
	if to.y < terrain_view.terrain.height:
		grains[to] = grains[from]
		sideways_steps[to] = sideways_steps.get(from, 0) + absi(to.x - from.x)
	grains.erase(from)
	sideways_steps.erase(from)

func _settle_order(a: Vector2i, b: Vector2i) -> bool:
	if a.y != b.y:
		return a.y > b.y
	return a.x < b.x if scan_left_to_right else a.x > b.x

func _cell_is_free(pixel: Vector2i) -> bool:
	var terrain := terrain_view.terrain
	return (
		pixel.x >= 0 and pixel.x < terrain.width
		and not terrain.is_solid(pixel.x, pixel.y)
		and not grains.has(pixel)
	)

func _draw() -> void:
	for pixel: Vector2i in grains:
		draw_rect(Rect2(Vector2(pixel), Vector2.ONE), grains[pixel])
