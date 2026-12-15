extends CanvasLayer

const Goat := preload("res://goats/goat.gd")
const MAX_PLATE_SCALE := 2
const PLATE_GAP := 4.0
const ACTIVE_GOAT_PLATE_MARGIN := 10.0
const PLATE_REAPPEAR_DELAY := 1.0
const ACTIVE_PLATE_BOTTOM_MARGIN := 12.0
const DAMAGE_LABEL_GAP := 4.0
const DAMAGE_RISE := 100.0

@onready var _plates: Node2D = $Plates
@onready var _damage_label: Label = $DamageLabel

var active_goat: Goat
var show_active_goat_hud := true
var weapons_panel: Control
var damage_progress := 0.0

var _anchors: Dictionary[Goat, Vector2] = {}
var _clear_elapsed: Dictionary[Goat, float] = {}
var _last_rects: Dictionary[Goat, Rect2] = {}
var _plate_scale := MAX_PLATE_SCALE
var _hud_goat: Goat
var _damage_goat: Goat


func track_goat(goat: Goat) -> void:
	var plate := goat.nameplate
	var bottom_center := Vector2(plate.size.x * 0.5, plate.size.y)
	_anchors[goat] = plate.position + bottom_center
	plate.reparent(_plates, false)
	plate.scale = Vector2.ONE * maxi(_plate_scale, 1)
	goat.tree_exiting.connect(_remove_goat.bind(goat), CONNECT_ONE_SHOT)
	plate.position = _preferred_rect(goat).position


func cycle_size() -> void:
	_plate_scale = wrapi(_plate_scale - 1, 0, MAX_PLATE_SCALE + 1)
	_plates.visible = _plate_scale > 0
	if _plates.visible:
		for goat in _anchors:
			goat.nameplate.scale = Vector2.ONE * _plate_scale


func show_damage(goat: Goat, amount: int) -> void:
	_damage_goat = goat
	# Keep the reviewed nameplate visible when the player has hidden the others.
	goat.nameplate.reparent(self, false)
	goat.nameplate.modulate.a = 1.0
	damage_progress = 0.0
	_damage_label.text = "-%d" % amount
	_damage_label.reset_size()
	_damage_label.show()
	_last_rects.clear()


func hide_damage() -> void:
	_damage_goat.nameplate.reparent(_plates, false)
	_damage_goat = null
	_damage_label.hide()
	_last_rects.clear()


func goat_at_screen_point(point: Vector2) -> Goat:
	if not _plates.visible:
		return null
	var hit: Goat
	for goat in _anchors:
		if show_active_goat_hud and goat == active_goat:
			continue
		var plate := goat.nameplate
		if not plate.is_visible_in_tree() or plate.modulate.a == 0.0:
			continue
		var local_point := plate.get_global_transform_with_canvas().affine_inverse() * point
		if Rect2(Vector2.ZERO, plate.size).has_point(local_point):
			hit = goat
	return hit


func _process(delta: float) -> void:
	_update_hud_nameplate()
	if not _plates.visible:
		_clear_elapsed.clear()
	_layout_plates()
	if _damage_goat != null:
		var plate := _damage_goat.nameplate
		var x := plate.position.x + (plate.size.x * plate.scale.x - _damage_label.size.x) * 0.5
		var y := plate.position.y - _damage_label.size.y - DAMAGE_LABEL_GAP - DAMAGE_RISE * damage_progress
		_damage_label.position = Vector2(x, y).round()
	if not _plates.visible or not is_instance_valid(active_goat):
		return
	var goat_to_screen := active_goat.get_global_transform_with_canvas()
	var nearby := (goat_to_screen * Rect2(active_goat.bitmap_body_rect())).grow(ACTIVE_GOAT_PLATE_MARGIN)
	for goat in _anchors:
		var plate := goat.nameplate
		if goat == active_goat or not plate.visible:
			plate.modulate.a = 1.0
			_clear_elapsed.erase(goat)
			continue
		var plate_rect := Rect2(plate.position, plate.size * plate.scale)
		if nearby.intersects(plate_rect):
			plate.modulate.a = 0.0
			_clear_elapsed.erase(goat)
			continue
		if plate.modulate.a != 0.0:
			continue
		var elapsed: float = _clear_elapsed.get(goat, -delta) + delta
		if elapsed >= PLATE_REAPPEAR_DELAY:
			plate.modulate.a = 1.0
			_clear_elapsed.erase(goat)
		else:
			_clear_elapsed[goat] = elapsed


func _update_hud_nameplate() -> void:
	var next_hud_goat: Goat
	if _plates.visible and show_active_goat_hud and is_instance_valid(active_goat) and _anchors.has(active_goat):
		next_hud_goat = active_goat
	if _hud_goat != next_hud_goat:
		if is_instance_valid(_hud_goat):
			_hud_goat.nameplate.reparent(_plates, false)
		_hud_goat = next_hud_goat
		if _hud_goat != null:
			_hud_goat.nameplate.reparent(weapons_panel.get_parent(), false)
	if _hud_goat == null:
		return

	var view := get_viewport().get_visible_rect()
	var active_plate_bottom := view.end.y - ACTIVE_PLATE_BOTTOM_MARGIN
	if weapons_panel.is_visible_in_tree():
		active_plate_bottom = (weapons_panel.get_global_transform_with_canvas() * Vector2.ZERO).y - PLATE_GAP
	var plate := _hud_goat.nameplate
	var size := plate.size * plate.scale
	plate.position = Vector2(view.get_center().x - size.x * 0.5,
			roundf(active_plate_bottom - size.y))
	plate.show()


func _layout_plates() -> void:
	var rects: Dictionary[Goat, Rect2] = {}
	if _damage_goat != null:
		var rect := _preferred_rect(_damage_goat)
		var view := get_viewport().get_visible_rect()
		var maximum := view.end - rect.size
		var minimum := view.position + Vector2(0, _damage_label.size.y + DAMAGE_LABEL_GAP + DAMAGE_RISE)
		rect.position = rect.position.clamp(minimum.min(maximum), maximum)
		rects[_damage_goat] = rect
	if _plates.visible:
		for goat in _anchors:
			if goat != _hud_goat and goat != _damage_goat and goat.nameplate.visible:
				rects[goat] = _preferred_rect(goat)
	if rects == _last_rects:
		return
	_last_rects = rects
	var occupied: Array[Rect2] = []
	for goat in rects:
		var rect := rects[goat]
		rect.position = _place_plate(rect, occupied)
		goat.nameplate.position = rect.position
		occupied.append(rect.grow(PLATE_GAP))


func _preferred_rect(goat: Goat) -> Rect2:
	var plate := goat.nameplate
	var screen_anchor := goat.get_global_transform_with_canvas() * _anchors[goat]
	var size := plate.size * plate.scale
	return Rect2((screen_anchor - Vector2(size.x * 0.5, size.y)).round(), size)


func _place_plate(rect: Rect2, occupied: Array[Rect2]) -> Vector2:
	var origin := rect.position
	var xs := [origin.x]
	var ys := [origin.y]
	var clear := true
	for obstacle in occupied:
		if rect.intersects(obstacle):
			clear = false
		# A closest free position can sit flush against any earlier plate.
		xs.append(obstacle.position.x - rect.size.x)
		xs.append(obstacle.end.x)
		ys.append(minf(obstacle.position.y - rect.size.y, origin.y))
		ys.append(minf(obstacle.end.y, origin.y))
	if clear:
		return origin

	var best := origin
	var best_overlap := INF
	var best_cost := INF
	for y: float in ys:
		for x: float in xs:
			rect.position = Vector2(x, y)
			var rect_offset := rect.position - origin
			# Prefer raising a plate over an equally long sideways move.
			var cost := rect_offset.length_squared() + 0.5 * rect_offset.x ** 2
			if best_overlap == 0.0 and cost >= best_cost:
				continue
			var overlap := 0.0
			for obstacle in occupied:
				overlap += rect.intersection(obstacle).get_area()
			if overlap < best_overlap or (overlap == best_overlap and cost < best_cost):
				best = rect.position
				best_overlap = overlap
				best_cost = cost
	return best


func _remove_goat(goat: Goat) -> void:
	if goat == _hud_goat:
		_hud_goat = null
	_anchors.erase(goat)
	_clear_elapsed.erase(goat)
	_last_rects.clear()
	if is_instance_valid(goat.nameplate):
		goat.nameplate.queue_free()
