extends "res://goats/goat_controller.gd"

const AIRSTRIKE := preload("res://Weapons/airstrike.tscn")
const AIRSTRIKE_DRIFT_SPEED := 30.0
const AIRSTRIKE_OFFSETS := [-30.0, -10.0, 10.0, 30.0]
const AIRSTRIKE_DURATION := 0.5
const Goat := preload("res://goats/goat.gd")
const MODE_SELECTION_ACTIONS := {
	&"select_goat_mode": Goat.Mode.GOAT_ONLY,
	&"select_grapple": Goat.Mode.GRAPPLE,
	&"select_missile": Goat.Mode.LAUNCHER,
	&"select_grenade": Goat.Mode.GRENADE,
	&"select_rockets": Goat.Mode.ROCKETS,
	&"select_cannon": Goat.Mode.CANNON,
	&"select_homing": Goat.Mode.HOMING,
	&"select_airstrike": Goat.Mode.AIRSTRIKE,
	&"select_laser": Goat.Mode.LASER,
	&"select_turret": Goat.Mode.TURRET,
	&"select_dirt": Goat.Mode.DIRT,
	&"select_mines": Goat.Mode.MINES,
}
const WEAPON_METERS: Dictionary[Goat.Mode, NodePath] = {
	Goat.Mode.GOAT_ONLY: ^"GoatB/GoatM",
	Goat.Mode.GRAPPLE: ^"GrappleB/GrappleM",
	Goat.Mode.LAUNCHER: ^"MissileB/MissileM",
	Goat.Mode.GRENADE: ^"GrenadeB/GrenadeM",
	Goat.Mode.ROCKETS: ^"RocketsB/RocketM",
	Goat.Mode.CANNON: ^"CannonB/CannonM",
	Goat.Mode.HOMING: ^"HomingB/HomingM",
	Goat.Mode.AIRSTRIKE: ^"AirstrikeB/AirstrikeM",
	Goat.Mode.LASER: ^"LaserB/LaserM",
	Goat.Mode.TURRET: ^"TurretB/TurretM",
	Goat.Mode.DIRT: ^"DirtB/DirtM",
	Goat.Mode.MINES: ^"MinesB/MineM",
}
const SELECTED_WEAPON_LABEL_COLOR := Color("#ff3f51")
const DISABLED_WEAPON_LABEL_COLOR := Color("#808080")
const GOAT_SCENE := preload("res://goats/goat.tscn")
const GoatHurtbox := preload("res://goats/goat_hurtbox.gd")
const LevelItem := preload("res://goats/level_item.gd")
const ProximityMine := preload("res://Weapons/proximity_mine.gd")
const PROXIMITY_MINE := preload("res://Weapons/proximity_mine.tscn")
const MINE_SHOT_INTERVAL := 0.2
const MINE_LAUNCH_VELOCITY := Vector2(78.0, -22.75)
const SECOND_MINE_RANGE_MULTIPLIER := 1.35
const DirtDrop := preload("res://Weapons/dirt_drop.gd")
const DIRT_PROJECTILE := preload("res://Weapons/dirt_projectile.tscn")
const TURRET := preload("res://Weapons/turret.tscn")
const TURRET_BULLET := preload("res://Weapons/bullet.tscn")
const TURRET_BULLET_GOAT_DAMAGE := 3
const MINI_BLAST_RADIUS := 2
const MINI_BLAST_SCORCH_WIDTH := 2
const Turret := preload("res://Weapons/turret.gd")
const TurretHurtbox := preload("res://Weapons/turret_hurtbox.gd")
const TURRET_BLAST_DAMAGE := 25
# The standing goat sprite is 12 pixels long at 2x scale.
const TURRET_PLACEMENT_DISTANCE := 32.0
const WindLeaves := preload("res://goats/wind_leaves.gd")
const Crow := preload("res://goats/crow.gd")
const CROW_SPAWN_INTERVAL := 10.0
const BLAST_DIRT_TEXTURE := preload("res://sprites/dirt-16x16.png")
const CONTACT_KNOCKBACK_SHARE := 0.65
const BLAST_DIRT_FRAME_SIZE := 16
# Opaque pixel counts in the sheet's seven frames, largest to smallest.
const BLAST_DIRT_PIXELS := [148, 112, 76, 52, 24, 12, 4]
const EXPLOSION_TEXTURE := preload("res://sprites/explosion-40x40.png")
const EXPLOSION_FRAME_SECONDS := 0.07
const SMOKE_TEXTURE := preload("res://sprites/smoke-16x16.png")
const SMOKE_FRAME_COUNT := 7
const SMOKE_FRAME_SECONDS := 0.04
const SMOKE_SPAWN_RADIUS := 24.0
const TRAIL_SMOKE_MIN_START_FRAME := 3
const TRAIL_SMOKE_MAX_START_FRAME := 4
const TRAIL_SMOKE_FRAME_SECONDS := 0.16
const TRAIL_SMOKE_JITTER := 4.0
const TRAIL_SMOKE_RISE_SPEED := 20.0
const TRAIL_SMOKE_WIND_SPEED := 20.0
const DIRT_GRAVITY := 400.0
const GRAPPLE_RANGE := 500.0
const GRAPPLE_FULL_CHARGE_SPEED_MULTIPLIER := 1.25
const GRAPPLE_CHUNK_PIXELS := 2.0
const HOOK_CATCH_RADIUS := 2 # Terrain pixels from the center to the outer prongs.
const ROPE_COLOR := Color("#fadba3")
const HOOK_TEXTURE := preload("res://sprites/hook-7x7.png")
const HOOK_FRAME_DURATION := 0.08
const GRAPPLE_REEL_SPEED := 80.0
const GRAPPLE_REEL_MOMENTUM_EXPONENT := 1.5
const GRAPPLE_SWING_ACCELERATION := 300.0
const GRAPPLE_SWING_DRAG := 0.18 # Per second, applied to tangential speed.
const GRAPPLE_MAX_SPEED := 360.0 # Six world pixels per 60 Hz tick.
const GRAPPLE_SWING_RESTITUTION := 0.75
const GRAPPLE_BOUNCE_HEIGHT := 24.0 # Standing sprite height in world pixels.
const GRAPPLE_BOUNCE_STRENGTH := 0.75
const GRAPPLE_BOUNCE_COOLDOWN := 2.0
const LASER_RANGE := 150.0
const LASER_CARVE_RADIUS := 8
const LASER_CONTACT_SECONDS := 0.25
const LASER_MISS_SECONDS := 1.0
const LASER_HIT_SECONDS := 2.0
const ACTIVE_GOAT_ARROW_TEXTURE := preload("res://sprites/arrow-16x16.png")
const ACTIVE_GOAT_ARROW_FRAME_SECONDS := 0.08
const ACTIVE_GOAT_ARROW_OFFSET := Vector2(0, -44)
const OFFSCREEN_ARROW_MARGIN := 40.0
const CAMERA_DRAG_THRESHOLD := 4.0
const CAPTURED_MOUSE_SENSITIVITY := 2.0
const ZOOM_TRANSITION_SECONDS := 0.25
const MATCH_CAMERA_HOLD_MSEC := 1000
const CAMERA_MIN_ZOOM := 0.5
const GOAT_SWITCH_CAMERA_SECONDS := 0.3
const CAMERA_FOLLOW_IDLE_MSEC := 500
const CAMERA_FOLLOW_MOVE_PIXELS := 50.0
const ZOOM_PEAK_BLOCK_SIZE := 10.0
const FRAME_ADVANCE_HOLD_MSEC := 250
const RETREAT_SECONDS := 5.0
const TURN_SETTLE_SECONDS := 0.15
const DAMAGE_DISPLAY_SECONDS := 1.5

enum TurnPhase { PRACTICE, MOVE, RETREAT, WAIT, DAMAGE, FINISHED }

class CameraControls extends Node:
	signal input_received(event: InputEvent)

	func _input(event: InputEvent) -> void:
		input_received.emit(event)


# A straight run of pinned chunks only needs its last joint stored.
class RopeBend:
	var joint: Vector2
	var pinned_length: float
	var winding: float


class Team:
	var id: int
	var team_name: String
	var color: Color
	var goats: Array[Goat] = []

	func _init(team_id: int, display_name: String, team_color: Color) -> void:
		id = team_id
		team_name = display_name
		color = team_color


class WeaponStartingState:
	enum Kind { UNLIMITED, OFF, DELAYED, LIMITED, DISABLED }

	var kind: Kind
	var ammo: int
	var turns_remaining: int

	func _init(state_kind: Kind, starting_ammo: int = 0, wait_turns: int = 0) -> void:
		kind = state_kind
		ammo = clampi(starting_ammo, 0, 6)
		turns_remaining = clampi(wait_turns, 0, 8) if kind == Kind.DELAYED else 0
		if kind == Kind.DELAYED and turns_remaining == 0:
			kind = Kind.LIMITED
			ammo = 1
		if kind == Kind.LIMITED and ammo == 0:
			kind = Kind.DISABLED

	func is_available() -> bool:
		return kind == Kind.UNLIMITED or kind == Kind.LIMITED


class MatchSetup:
	var filename: String
	var image: Image
	var spawn_terrain: Terrain
	var rosters: Dictionary[int, Dictionary]
	var positions: Array[Vector2]
	var colors: PackedStringArray
	var weapon_starting_states := default_weapon_starting_states()

	static func default_weapon_starting_states() -> Dictionary[Goat.Mode, WeaponStartingState]:
		return {
			Goat.Mode.GRAPPLE: WeaponStartingState.new(WeaponStartingState.Kind.LIMITED, 3),
			Goat.Mode.LAUNCHER: WeaponStartingState.new(WeaponStartingState.Kind.UNLIMITED),
			Goat.Mode.GRENADE: WeaponStartingState.new(WeaponStartingState.Kind.UNLIMITED),
			Goat.Mode.ROCKETS: WeaponStartingState.new(WeaponStartingState.Kind.LIMITED, 2),
			Goat.Mode.CANNON: WeaponStartingState.new(WeaponStartingState.Kind.LIMITED, 2),
			Goat.Mode.HOMING: WeaponStartingState.new(WeaponStartingState.Kind.DELAYED, 0, 3),
			Goat.Mode.AIRSTRIKE: WeaponStartingState.new(WeaponStartingState.Kind.DELAYED, 0, 4),
			Goat.Mode.LASER: WeaponStartingState.new(WeaponStartingState.Kind.LIMITED, 3),
			Goat.Mode.TURRET: WeaponStartingState.new(WeaponStartingState.Kind.OFF),
			Goat.Mode.DIRT: WeaponStartingState.new(WeaponStartingState.Kind.LIMITED, 1),
			Goat.Mode.MINES: WeaponStartingState.new(WeaponStartingState.Kind.LIMITED, 1),
		}


const WALK_HOLD_MSEC := 80
const wind_max := 6
const ROCKET := preload("res://Weapons/rocket.tscn")
const ROCKET_INTERVAL := 0.250
const ROCKET_MIN_SPREAD_DEGREES := 2.0
const ROCKET_MAX_SPREAD_DEGREES := 5.0
const ROCKET_SPEED_MULTIPLIER := 0.5
const ROCKET_BLAST_RADIUS := 9
const ROCKET_EXPLOSION_SCALE := 0.5
const GOAT_DEATH_BLAST_DAMAGE := 25
const FALL_DAMAGE := 5
const Cannon := preload("res://Weapons/cannon.gd")
const CANNON := preload("res://Weapons/cannon.tscn")
const CANNON_SPREAD_DEGREES := 3.0
const CANNON_DAMAGE := 25
const DEFAULT_EXPLOSION_RADIUS := 18.0
const EXPLOSION_SHAKE_DURATION := 0.25
const EXPLOSION_SHAKE_PIXELS := 5.0
const MAX_STEP_UP := 2
const MAX_STEP_DOWN := 2
const TERRAIN_BURN_COLOR := Color("#4c4947")
const LEVELS_DIR := "res://levels/"
const DEFAULT_LEVEL := "level2.png"
const LEVEL_SIZE := Vector2i(1920, 1080)
const TEAM_COLORS_PATH := "res://colors.cfg"
const TUNING_PATH := "user://goats_newtest_tuning.cfg"
const TUNING_SECTION := "tuning"
const TUNING_FLAGS := ["wind_random", "click_to_select_goat", "unlimited_weapons"]
const TUNING_FLOORS := {
	"jump_minimum_x": 1.0,
	"jump_minimum": 1.0,
	"jump_maximum_x": 1.0,
	"jump_maximum": 1.0,
	"jump_charge_time": 0.1,
	"fire_charge_time": 0.1,
	"fire_min_amount": 0.1,
	"fire_max_amount": 0.1,
	"explosion_radius": 1.0,
	"knockback_speed_per_damage": 0.0,
	"gravity_scale": 0.05,
	"fall_control_loss_distance": 1.0,
	"fall_animation_distance": 0.0,
	"wind_scale": 0.0,
}

@export var aim_speed := 90.0
@export var cursor_distance := 40.0
@export var knockback_speed_per_damage := 1.0
@export_range(1, 8, 1) var camera_max_zoom := 2

@onready var goat_container: Node2D = $Goats
@onready var arena_camera: Camera2D = $ArenaCamera
@onready var background: TextureRect = $Sky/Background
@onready var offscreen_arrow: Sprite2D = $GoatIndicator/Arrow
@onready var weapon_label: Label = $GoatIndicator/WeaponLabel
@onready var match_status_label: Label = $GoatIndicator/MatchStatus
@onready var weapons_panel: Control = $WeaponsCanvas/Weapons
@onready var current_weapon_label: Label = $WeaponsCanvas/Weapons/CurrentWeapon

var weapon_states: Dictionary[Goat.Mode, WeaponStartingState] = {}
var weapon_buttons: Dictionary[Goat.Mode, TextureButton] = {}
var weapon_button_labels: Dictionary[Goat.Mode, Label] = {}
@onready var zoom_pixelation: ColorRect = $ZoomEffect/Pixelation
@onready var zoom_material: ShaderMaterial = zoom_pixelation.material
@onready var camera_zoom_level := arena_camera.zoom.x
@onready var terrain_view: TerrainView = $Terrain
@onready var cloud_layers := [$Sky/CloudsFar, $Sky/CloudsMiddle, $Sky/CloudsNear]
@onready var leaf_layers := [$Sky/LeavesFar, $Sky/LeavesMiddle, $Sky/LeavesNear]
@onready var max_leaf_count := leaf_layers.size() * WindLeaves.MAX_LEAVES
@onready var sky_layers := cloud_layers + leaf_layers
@onready var camera_target := arena_camera.position
@onready var camera_rest_offset := arena_camera.offset
@onready var console: ArenaConsole = $Console

var fire_charge_time := 2.0
var fire_min_amount := 0.25
var fire_max_amount := 3.0
var explosion_radius := DEFAULT_EXPLOSION_RADIUS
var dirt_settle_time := 1.0
var dirt_diagonal_steps := 2
var scorch_radius_modifier := 3.0
var level_filename := DEFAULT_LEVEL
var walk_start_msec := 0
const Homing := preload("res://Weapons/homing.gd")
const TARGET_CURSOR_SPEED := 240.0
var target_marker: Sprite2D
var selecting_target := false
var shot_charge := 0.0
var is_charging_shot := false
var jump_unavailable := false
var shot_released := false
var outstanding_rockets := 0
var outstanding_airstrike_drops := 0
var outstanding_turret_bullets := 0
var rocket_burst: Tween
var rocket_burst_shooter: Goat
var mine_burst: Tween
var active_projectile: Projectile
var launched_turret: Turret
var active_dirt_drops := 0
var blast_hit_goats: Array[Goat] = []
var pending_item_blasts: Array[Callable] = []
var pending_goat_respawns: Array[Goat] = []
var active_goat_to_respawn: Goat
var mouse_unlocked := true
var pointer_press_position := Vector2.INF
var pointer_pressed_goat: Goat
var pointer_pressed_sprite_goat: Goat
var camera_dragging := false
var dragged_goat: Goat
var goat_drag_offset := Vector2.ZERO
var match_camera_intro := false
var camera_shake: Tween
var camera_zoom_transition: Tween
var camera_goat_transition: Tween
var last_manual_camera_msec := -CAMERA_FOLLOW_IDLE_MSEC
var camera_follow_origin: Vector2
var camera_follow_armed := false
var camera_follows_goat := false
var active_goat_arrow: Sprite2D
var arena_bounds: Rect2
var projectile_bounds: Rect2
var terrain: Terrain
var crow: Crow
var grapple_line := Node2D.new()
var grapple_start_pixel := Vector2i.ZERO
var grapple_end_pixel := Vector2i.ZERO
var hook := Sprite2D.new()
var hook_animation_elapsed := 0.0
var hook_flying := false
var hook_velocity := Vector2.ZERO
var grapple_attached := false
var grapple_target: Area2D
var grapple_target_offset := Vector2.ZERO
var grapple_anchor := Vector2.ZERO
var grapple_length := 0.0:
	set(value):
		grapple_length = clampf(value, 0.0, GRAPPLE_RANGE)
var grapple_bends: Array[RopeBend] = []
var laser_line := Node2D.new()
var laser_start_pixel := Vector2i.ZERO
var laser_end_pixel := Vector2i.ZERO
var laser_elapsed := 0.0
var laser_hit_terrain := false
var laser_has_contact := false
var laser_contact_time := 0.0
var laser_origin: Vector2
var laser_motion: Vector2
var goat_body: Rect2i
var wind_scale := 4.0
var wind_speed := 0
var wind_random := true
var click_to_select_goat := true
var unlimited_weapons := false
var cloud_count := 15
var leaf_count := 30
var teams: Dictionary[int, Team] = {}
var goats: Array[Goat] = []
var solid_items: Array[LevelItem] = []
static var _next_match: MatchSetup
var _match_setup: MatchSetup
var turn_phase := TurnPhase.PRACTICE
var team_turn_order: Array[Team] = []
var cannon_followup_pending := false
var retreat_remaining := 0.0
var turn_settle_elapsed := 0.0
var pending_goat_damage: Dictionary[Goat, int] = {}
var damage_goat: Goat
var damage_start_health := 0
var damage_display_remaining := 0.0
var pending_frame_steps := 0
var frame_step_started := false
var frame_advance_hold_deadline_msec := 0
var frame_advance_playing := false


func _ready() -> void:
	_match_setup = _next_match
	_next_match = null
	_load_tuning()
	var starting_states := MatchSetup.default_weapon_starting_states() if _match_setup == null \
			else _match_setup.weapon_starting_states
	_setup_weapon_panel(starting_states)
	if _match_setup != null:
		level_filename = _match_setup.filename
	arena_camera.limit_enabled = false
	_setup_level()
	if _match_setup != null:
		_create_match_goats()
	for child in goat_container.get_children():
		if child is Goat:
			goats.append(child)
	if _match_setup == null:
		active_goat = goats[0]
		var player_team := Team.new(active_goat.team_id, "Blue", Color.CORNFLOWER_BLUE)
		teams[player_team.id] = player_team
	for target in goats:
		target.damaged.connect(_knock_back_goat.bind(target))
		target.died.connect(_on_goat_died.bind(target))
		if teams.has(target.team_id):
			teams[target.team_id].goats.append(target)
		if _match_setup != null:
			target.queue_damage = _queue_goat_damage.bind(target)
	if _match_setup != null:
		team_turn_order.assign(teams.values())
		team_turn_order.shuffle()
		for team in team_turn_order:
			team.goats.shuffle()
		turn_phase = TurnPhase.MOVE
		active_goat = _next_match_goat()
		active_goat.status = Goat.Status.ACTIVE
	$Nameplates.active_goat = active_goat
	$Nameplates.weapons_panel = weapons_panel
	if not _is_weapon_available(active_goat.mode):
		active_goat.mode = Goat.Mode.GOAT_ONLY
	_update_weapon_selection()
	goat_body = active_goat.bitmap_body_rect()
	for target in goats:
		_reset_fall_state(target)
	grapple_line.draw.connect(_draw_grapple_line)
	grapple_line.hide()
	grapple_line.z_as_relative = false
	grapple_line.z_index = 1
	terrain_view.add_child(grapple_line)
	hook.texture = HOOK_TEXTURE
	hook.hframes = 8
	hook.vframes = 4
	grapple_line.add_child(hook)
	laser_line.draw.connect(func(): _draw_pixel_span(laser_line, laser_start_pixel, laser_end_pixel, Color.WHITE))
	laser_line.hide()
	laser_line.z_as_relative = false
	laser_line.z_index = grapple_line.z_index
	laser_line.self_modulate = Color("#ff3f51")
	terrain_view.add_child(laser_line)
	for target in goats:
		if target != active_goat:
			target.mode = Goat.Mode.GOAT_ONLY
		target.mode_changed.connect(_on_goat_mode_changed.bind(target))
	for layer in sky_layers:
		layer.setup(arena_bounds)
	_apply_cloud_count()
	_apply_leaf_count()
	_set_wind(randi_range(-wind_max, wind_max) if wind_random else wind_speed)
	arena_camera.process_mode = Node.PROCESS_MODE_ALWAYS
	var camera_controls := CameraControls.new()
	camera_controls.input_received.connect(_handle_camera_input)
	arena_camera.add_child(camera_controls)
	get_tree().physics_frame.connect(_advance_paused_simulation)
	get_tree().process_frame.connect(_process_frame_step)
	get_window().focus_exited.connect(_reset_pointer_gesture)
	get_window().focus_exited.connect(_release_frame_advance)
	_update_mouse_mode()
	get_viewport().size_changed.connect(func() -> void:
		if arena_camera.limit_enabled:
			_clamp_camera_position()
	)
	_update_camera_parallax()
	if _match_setup != null:
		_begin_match_camera_intro()
	arena_camera.force_update_scroll()
	for target in goats:
		$Nameplates.track_goat(target)
	console.list_variables = _list_console_variables
	console.set_variable = _set_console_variable
	console.load_level = _load_console_level
	console.reset_level = _reload_level
	console.start_match = _start_match
	_show_active_goat_arrow()
	_try_spawn_crow()
	var crow_timer := Timer.new()
	crow_timer.wait_time = CROW_SPAWN_INTERVAL
	crow_timer.timeout.connect(_try_spawn_crow)
	add_child(crow_timer)
	crow_timer.start()
	var goat_idle_timer := Timer.new()
	goat_idle_timer.wait_time = 4.0
	goat_idle_timer.timeout.connect(_play_random_goat_idle)
	add_child(goat_idle_timer)
	goat_idle_timer.start()


func _play_random_goat_idle() -> void:
	var screen := get_viewport_rect()
	var inactive_goats: Array[Goat] = []
	var onscreen_goats: Array[Goat] = []
	for target in goats:
		if target == active_goat or not target.can_play_idle_animation() or not _is_grounded(target):
			continue
		inactive_goats.append(target)
		var body_on_screen := target.get_global_transform_with_canvas() * Rect2(target.bitmap_body_rect())
		if target.is_visible_in_tree() and screen.intersects(body_on_screen):
			onscreen_goats.append(target)
	if not onscreen_goats.is_empty():
		onscreen_goats.pick_random().play_idle_animation()
	elif not inactive_goats.is_empty():
		inactive_goats.pick_random().play_idle_animation()


func _try_spawn_crow() -> void:
	if is_instance_valid(crow):
		return

	arena_camera.force_update_scroll()
	var viewport_to_terrain := terrain_view.get_global_transform_with_canvas().affine_inverse()
	var visible_area := viewport_to_terrain * get_viewport_rect()
	var direction := 1 if randf() < 0.5 else -1
	var middle_x := visible_area.get_center().x
	var perches: Array[Vector2] = []
	var near_perches: Array[Vector2] = []
	var first_column := maxi(0, ceili(visible_area.position.x))
	var last_column := mini(terrain.width - 1, floori(visible_area.end.x))
	for x in range(first_column, last_column + 1):
		var surface_y := terrain.surface_y(x)
		var feet := Vector2(x, surface_y)
		if surface_y < terrain.height and visible_area.has_point(feet):
			perches.append(feet)
			if (feet.x - middle_x) * direction <= 0.0:
				near_perches.append(feet)
	if perches.is_empty():
		return

	var perch: Vector2 = (near_perches if not near_perches.is_empty() else perches).pick_random()
	var entry_x := visible_area.position.x if direction > 0 else visible_area.end.x
	var entry_y := visible_area.position.y + randf() * visible_area.size.y / 3.0
	var entry := Vector2(entry_x - direction * Crow.FRAME_SIZE, entry_y)
	crow = Crow.new()
	terrain_view.add_child(crow)
	crow.visit(entry, perch, terrain.width)


func _setup_level() -> void:
	var image := _read_level_image(level_filename) if _match_setup == null \
			else _match_setup.image
	if image == null or image.get_size() != LEVEL_SIZE:
		push_warning("Could not load level %s. Using %s." % [level_filename, DEFAULT_LEVEL])
		level_filename = DEFAULT_LEVEL
		image = terrain_view.level_preview.texture.get_image()
	if _match_setup != null and image == _match_setup.image:
		terrain = _match_setup.spawn_terrain
		_match_setup.spawn_terrain = null
		if terrain == null:
			terrain = Terrain.from_image(image)
	else:
		_prepare_level_image(image)
		terrain = Terrain.from_image(image)
	arena_bounds = Rect2(Vector2.ZERO, Vector2(image.get_size()) * terrain_view.scale)
	projectile_bounds = Rect2(arena_bounds.position - arena_bounds.size * 0.5, arena_bounds.size * 2.0)

	var sky: Polygon2D = $Sky
	sky.polygon = PackedVector2Array([
		Vector2.ZERO, Vector2(arena_bounds.size.x, 0), arena_bounds.end, Vector2(0, arena_bounds.size.y),
	])
	background.size = arena_bounds.size
	RenderingServer.set_default_clear_color(sky.color)
	arena_camera.limit_left = 0
	arena_camera.limit_top = 0
	arena_camera.limit_right = roundi(arena_bounds.end.x)
	arena_camera.limit_bottom = roundi(arena_bounds.end.y)

	terrain_view.setup(terrain, image)
	for child in $Items.get_children():
		if _match_setup != null:
			$Items.remove_child(child)
			child.queue_free()
			continue
		if child is LevelItem:
			var bounds: Rect2 = child.collision_bounds_in(terrain_view)
			var grounded := _grounded_item_bounds(terrain, bounds)
			if not grounded.has_area():
				child.queue_free()
				continue
			var offset := grounded.position - bounds.position
			if child is ProximityMine:
				child.get_blast_radius = _blast_radius_pixels
				child.solid_items = solid_items
				if offset.y > 0.0:
					offset.y = 0.0 # Let the mine fall to the sampled surface during play.
			child.global_position = terrain_view.to_global(terrain_view.to_local(child.global_position) + offset)
			child.terrain_view = terrain_view
			child.exploded.connect(_queue_item_blast)
			if child.solid_for_goats:
				solid_items.append(child)
				child.tree_exiting.connect(func() -> void: solid_items.erase(child))
				child.limit_fall_distance = _limit_item_fall


func _grounded_item_bounds(mask: Terrain, bounds: Rect2) -> Rect2:
	# Use the same bottom-center support pixel as LevelItem's falling physics.
	var x := floori(bounds.get_center().x)
	var y := clampi(floori(bounds.end.y), 0, mask.height)
	while y > 0 and mask.is_solid(x, y - 1) and mask.is_solid(x, y):
		y -= 1
	while y < mask.height and not mask.is_solid(x, y):
		y += 1
	if y == mask.height:
		return Rect2()
	return Rect2(Vector2(bounds.position.x, y - bounds.size.y), bounds.size)


func _create_match_goats() -> void:
	for child in goat_container.get_children():
		if child is Goat:
			goat_container.remove_child(child)
			child.queue_free()

	var spawn_index := 0
	var color_index := 0
	for team_id in _match_setup.rosters:
		var roster: Dictionary = _match_setup.rosters[team_id]
		var color := Color.from_string(_match_setup.colors[color_index], Color.WHITE)
		teams[team_id] = Team.new(team_id, roster["name"], color)
		color_index = (color_index + 1) % _match_setup.colors.size()
		var names: PackedStringArray = roster["goats"]
		for goat_name in names:
			var goat := GOAT_SCENE.instantiate() as Goat
			goat.goat_name = goat_name
			goat.team_id = team_id
			goat.team_color = color
			goat.mode = Goat.Mode.GOAT_ONLY
			goat.position = _match_setup.positions[spawn_index]
			goat_container.add_child(goat)
			spawn_index += 1


func _read_level_image(filename: String) -> Image:
	if not filename.is_valid_filename() or filename.get_extension().to_lower() != "png":
		return null
	var path := LEVELS_DIR + filename
	# Read the source PNG during development, including files the editor hasn't imported yet.
	if FileAccess.file_exists(path):
		var image := Image.new()
		if image.load_png_from_buffer(FileAccess.get_file_as_bytes(path)) == OK:
			return image
		return null
	if ResourceLoader.exists(path, "Texture2D"):
		var level_texture := load(path) as Texture2D
		if level_texture:
			return level_texture.get_image().duplicate() as Image
	return null


func _respawn_goat(body: Goat) -> void:
	body.position = _random_spawn_position(body)
	body.velocity = Vector2.ZERO
	_reset_fall_state(body)


func _random_spawn_position(body: Goat) -> Vector2:
	var preferred_x := randi_range(0, ceili(arena_bounds.size.x) - 1)
	# Cast down through the mask across the goat's feet so slopes cannot bury its body.
	for offset in ceili(arena_bounds.size.x):
		for x in [preferred_x + offset, preferred_x - offset]:
			var footprint := _bitmap_body_rect(Vector2(x, 0))
			if footprint.position.x < 0 or footprint.end.x > terrain.width:
				continue
			var surface := _spawn_surface(terrain, footprint)
			if surface < terrain.height:
				var at := Vector2(x, surface * terrain_view.scale.y - goat_body.end.y)
				if not _goat_at(body, at) and not _item_blocks_goat(at):
					return at
	push_error("Level bitmap has no solid spawn surface.")
	return Vector2(preferred_x, 0)


func _spawn_surface(mask: Terrain, footprint: Rect2i) -> int:
	var surface := mask.height
	for column in range(footprint.position.x, footprint.end.x):
		surface = mini(surface, mask.surface_y(column))
	return surface


func _prepare_level_image(image: Image) -> Color:
	image.convert(Image.FORMAT_RGBA8)
	var grass_color := image.get_pixel(3, image.get_height() - 1)
	image.fill_rect(Rect2i(0, image.get_height() - 1, 4, 1), Color(0, 0, 0, 0))
	return grass_color


func _match_spawn_positions(image: Image, mask: Terrain, grass_color: Color, count: int) -> Array[Vector2]:
	var positions: Array[Vector2] = []
	var stride := maxi(1, floori(goat_body.size.x / 4.0))
	var columns := range(randi_range(0, stride - 1), floori(mask.width * terrain_view.scale.x), stride)
	columns.shuffle()
	if grass_color.a >= 0.5:
		var colors := image.get_data().to_int32_array()
		# Match the signed RGBA8 words in the pixel buffer.
		var grass := PackedInt32Array([grass_color.to_abgr32()])[0]
		for x: int in columns:
			var footprint := _bitmap_body_rect(Vector2(x, 0))
			if footprint.position.x < 0 or footprint.end.x > mask.width:
				continue
			var center := footprint.get_center().x
			var candidates: Array[Vector2] = []
			var in_grass := false
			for y in mask.height:
				var is_grass := colors[y * mask.width + center] == grass
				if is_grass and not in_grass:
					var floor_y := _floor_above_grass(mask, footprint, y)
					if floor_y >= 0:
						candidates.append(Vector2(x, floor_y * terrain_view.scale.y - goat_body.end.y))
				in_grass = is_grass
			candidates.shuffle()
			if _add_spawn_positions(mask, candidates, count, positions):
				return positions

	# Search every sampled footprint for open floors, including unmarked cave floors.
	var floors: Array[Vector2] = []
	for x: int in columns:
		var footprint := _bitmap_body_rect(Vector2(x, 0))
		if footprint.position.x < 0 or footprint.end.x > mask.width:
			continue
		var air_rows := 0
		for y in mask.height:
			if mask.rect_is_free(footprint.position.x, y, footprint.size.x, 1):
				air_rows += 1
				continue
			if air_rows * terrain_view.scale.y >= goat_body.size.y:
				floors.append(Vector2(x, y * terrain_view.scale.y - goat_body.end.y))
			air_rows = 0
	for attempt in 4:
		floors.shuffle()
		if _add_spawn_positions(mask, floors, count, positions):
			break
		if attempt < 3:
			positions.clear()
	return positions


func _floor_above_grass(mask: Terrain, footprint: Rect2i, grass_y: int) -> int:
	# Find the nearest floor with full headroom, even if artwork rises above the grass.
	var air_rows := 0
	for y in range(grass_y - 1, -1, -1):
		if mask.rect_is_free(footprint.position.x, y, footprint.size.x, 1):
			air_rows += 1
			if air_rows * terrain_view.scale.y >= goat_body.size.y:
				return y + air_rows
		else:
			air_rows = 0
	return -1


func _add_spawn_positions(mask: Terrain, candidates: Array[Vector2], count: int, positions: Array[Vector2]) -> bool:
	var spacing_squared := pow(2 * goat_body.size.x, 2)
	for at in candidates:
		if positions.any(func(other: Vector2) -> bool:
			return at.distance_squared_to(other) < spacing_squared):
			continue
		if _has_spawn_walkway(mask, at):
			positions.append(at)
			if positions.size() == count:
				return true
	return false

func _has_spawn_walkway(mask: Terrain, at: Vector2) -> bool:
	for direction: int in [-1, 1]:
		var next := at
		for step in goat_body.size.x:
			next.x += direction
			next = _follow_slope(next, mask)
			var rect := _bitmap_body_rect(next)
			if rect.position.x < 0 or rect.end.x > mask.width or rect.position.y < 0:
				return false
			if not _body_is_free(next, mask) or _body_is_free(next + Vector2.DOWN, mask):
				return false
	return true

func _bitmap_body_rect(at: Vector2, snap_to_grid := true) -> Rect2i:
	# Cover every source pixel touched by the goat's world-space collision box.
	var origin := (at.round() if snap_to_grid else at) + Vector2(goat_body.position)
	var pixel_start := Vector2i((origin / terrain_view.scale).floor())
	var pixel_end := Vector2i(((origin + Vector2(goat_body.size)) / terrain_view.scale).ceil())
	return Rect2i(pixel_start, pixel_end - pixel_start)


func _body_is_free(at: Vector2, mask: Terrain = terrain) -> bool:
	var rect := _bitmap_body_rect(at)
	return mask.rect_is_free(rect.position.x, rect.position.y, rect.size.x, rect.size.y)


func _goat_at(body: Goat, at: Vector2) -> Goat:
	# All goat bodies share the same offset and size in arena coordinates.
	var box := Rect2(at, Vector2(goat_body.size))
	for other in goats:
		if other != body and other.status != Goat.Status.DEAD and box.intersects(Rect2(other.position, box.size)):
			return other
	return null


func _item_blocks_goat(at: Vector2) -> bool:
	var box := Rect2(at + Vector2(goat_body.position), Vector2(goat_body.size))
	for item in solid_items:
		if not item.is_queued_for_deletion() and box.intersects(item.collision_bounds_in(self)):
			return true
	return false


func _limit_item_fall(bounds: Rect2, distance: float) -> float:
	var to_terrain := terrain_view.global_transform.affine_inverse() * global_transform
	for goat in goats:
		var box := to_terrain * Rect2(goat.position + Vector2(goat_body.position), Vector2(goat_body.size))
		if bounds.position.x < box.end.x and bounds.end.x > box.position.x and bounds.end.y <= box.position.y:
			distance = minf(distance, box.position.y - bounds.end.y)
	return distance


func _is_grounded(body: Goat) -> bool:
	if body == dragged_goat:
		return false
	if grapple_attached and body == active_goat:
		return _grapple_contact(body.position + Vector2.DOWN * 0.25).y < -0.001
	var below := body.position + Vector2.DOWN
	return body.velocity.y >= 0.0 and (not _body_is_free(below) or _goat_at(body, below) or _item_blocks_goat(below))


func _move_goat(body: Goat, delta: float) -> float:
	var start := body.position
	var grounded := _is_grounded(body)
	var impact_velocity := body.velocity
	var motion := impact_velocity * delta
	var dy := 0.0 if grounded else _sweep_vertical(body, motion.y)
	body.position.y += dy
	if not is_equal_approx(dy, motion.y) or _is_grounded(body):
		var normal := Vector2.UP
		var ahead := body.position + Vector2.DOWN * signf(motion.y)
		var contact := _goat_at(body, ahead)
		if contact:
			_bump_goat(body, contact, Vector2.DOWN * signf(motion.y))
		elif not _item_blocks_goat(ahead):
			var snapped_position := Vector2(body.position.x, roundf(body.position.y))
			if not _goat_at(body, snapped_position) and not _item_blocks_goat(snapped_position):
				body.position = snapped_position
			normal = _estimate_ground_normal(body.position)
		body.velocity.y = 0.0
		if motion.y > 0.0 and (not grounded or body.is_bouncing):
			_handle_ground_impact(body, impact_velocity, normal)

	var target := body.position + Vector2(body.velocity.x * delta, 0.0)
	var follow_slope := grounded and not body.is_bouncing and not _body_is_free(body.position + Vector2.DOWN)
	body.position = _sweep_horizontal(body, target.x, follow_slope)
	if body.position.x != target.x:
		body.velocity.x = -body.velocity.x * bounce_restitution if body.is_bouncing else 0.0

	if _match_setup == null and _is_goat_out_of_bounds(body):
		_respawn_goat(body)
	return body.position.x - start.x


func _is_goat_out_of_bounds(body: Goat) -> bool:
	return body.position.y > arena_bounds.end.y or body.position.x < -goat_body.size.x \
			or body.position.x > arena_bounds.end.x + goat_body.size.x


func _handle_ground_impact(target: Goat, impact_velocity: Vector2, normal := Vector2.UP) -> void:
	var hard_fall := target.has_ground_position \
			and target.position.y - target.last_ground_position.y >= fall_control_loss_distance
	super(target, impact_velocity, normal)
	if _match_setup != null and hard_fall:
		# Rebounds on this surface are part of the same landing.
		target.last_ground_position = target.position
		_record_goat_damage(target, FALL_DAMAGE)


func _estimate_ground_normal(at: Vector2) -> Vector2:
	return _footprint_ground_normal(_bitmap_body_rect(at))


func _footprint_ground_normal(footprint: Rect2i) -> Vector2:
	var left := footprint.position.x
	var right := footprint.end.x - 1
	var feet := footprint.end.y
	var left_y := _nearby_surface_y(left, feet)
	var right_y := _nearby_surface_y(right, feet)
	if left_y == -1 or right_y == -1 or left == right:
		return Vector2.UP

	var run := (right - left) * terrain_view.scale.x
	var rise := (right_y - left_y) * terrain_view.scale.y
	if absf(rise) > run:
		return Vector2.UP
	var slope := clampf(rise / run, -0.65, 0.65)
	return Vector2(slope, -1.0).normalized()


func _knockback_velocity(at: Vector2, amount: int, hit_direction: Vector2) -> Vector2:
	var direction := hit_direction
	var on_item := _item_blocks_goat(at + Vector2.DOWN)
	if direction.is_zero_approx():
		direction = Vector2.UP if on_item else _estimate_ground_normal(at)
	elif on_item or not _body_is_free(at + Vector2.DOWN):
		# Give grounded goats enough lift to move sideways on a level hit.
		direction.y = minf(direction.y, -0.35)
		direction = direction.normalized()
	return direction * (amount * knockback_speed_per_damage)


func _knock_back_goat(amount: int, hit_direction: Vector2, target: Goat) -> void:
	blast_hit_goats.append(target)
	var kick := target.velocity
	if knockback_speed_per_damage != 0.0:
		kick = _knockback_velocity(target.position, amount, hit_direction)
	_start_goat_bounce(target, kick)


func _queue_goat_damage(amount: int, hit_direction: Vector2, target: Goat) -> void:
	_knock_back_goat(amount, hit_direction, target)
	_record_goat_damage(target, amount)


func _record_goat_damage(target: Goat, amount: int) -> void:
	pending_goat_damage[target] = pending_goat_damage.get(target, 0) + amount
	if target == active_goat and (turn_phase == TurnPhase.MOVE or turn_phase == TurnPhase.RETREAT):
		_begin_turn_wait()


func _start_goat_bounce(target: Goat, kick: Vector2) -> void:
	if target == active_goat and grapple_attached:
		_disconnect_grapple()
	if not target.is_bouncing:
		_reset_fall_state(target)
	target.velocity = kick
	target.is_bouncing = true
	target.show_bounce_pose()
	_interrupt_rocket_burst(target)
	if target == active_goat:
		is_charging_shot = false
		shot_released = false


func _bump_goat(body: Goat, other: Goat, direction: Vector2) -> void:
	if not body.is_bouncing:
		return
	var closing_speed := (body.velocity - other.velocity).dot(direction)
	# Ignore resting contact and goats already rebounding away from one another.
	if closing_speed <= 0.0 or body.velocity.dot(direction) <= 0.0:
		return
	var kick := direction * closing_speed * CONTACT_KNOCKBACK_SHARE
	if _is_grounded(other):
		if direction.y > 0.0:
			var side := 1.0 if other.position.x >= body.position.x else -1.0
			kick.x = side * kick.y * 0.5
		kick.y = -maxf(absf(kick.y), absf(kick.x) * 0.35)
	_start_goat_bounce(other, other.velocity + kick)


func _spread_blast_knockback() -> void:
	# Seed the whole blast first so a goat in the damage radius keeps its own kick.
	var i := 0
	while i < blast_hit_goats.size():
		var source := blast_hit_goats[i]
		i += 1
		# Movement sweeps can leave up to one world pixel between resting bodies.
		var reach := Rect2(source.position, Vector2(goat_body.size)).grow(1.0)
		for other in goats:
			if other.status == Goat.Status.DEAD or other in blast_hit_goats \
					or not reach.intersects(Rect2(other.position, Vector2(goat_body.size)), true):
				continue
			blast_hit_goats.append(other)
			_start_goat_bounce(other, source.velocity * CONTACT_KNOCKBACK_SHARE)
	blast_hit_goats.clear()


func _nearby_surface_y(x: int, feet: int) -> int:
	# Search around the feet so an overhang far above doesn't affect the rebound.
	for y in range(maxi(0, feet - 1), mini(terrain.height, feet + 9)):
		if terrain.is_solid(x, y) and not terrain.is_solid(x, y - 1):
			return y
	return -1


func _sweep_horizontal(body: Goat, target_x: float, follow_slope: bool) -> Vector2:
	var at := body.position
	if at.x == target_x and not follow_slope:
		return at
	var start_x := at.x
	var steps := maxi(1, ceili(absf(target_x - start_x)))
	for i in range(1, steps + 1):
		# Reach the exact target on a clear path so rounding cannot look like a wall hit.
		var next := Vector2(lerpf(start_x, target_x, float(i) / steps), at.y)
		if follow_slope:
			next = _follow_slope(next)
		if not _body_is_free(next) or _item_blocks_goat(next):
			break
		var contact := _goat_at(body, next)
		if contact:
			_bump_goat(body, contact, Vector2.RIGHT * signf(target_x - start_x))
			break
		at = next
	return at


func _follow_slope(at: Vector2, mask: Terrain = terrain) -> Vector2:
	# The step limits are in bitmap pixels, while the goat moves in world pixels.
	var max_step_up := roundi(MAX_STEP_UP * terrain_view.scale.y)
	var max_step_down := roundi(MAX_STEP_DOWN * terrain_view.scale.y)
	for up in range(max_step_up + 1):
		var candidate := at - Vector2(0, up)
		if _body_is_free(candidate, mask):
			for down in max_step_down:
				if not _body_is_free(candidate + Vector2.DOWN, mask):
					break
				candidate.y += 1.0
			return candidate
	return at


func _sweep_vertical(body: Goat, distance: float) -> float:
	var steps := maxi(1, ceili(absf(distance)))
	var step_y := distance / steps
	var moved := 0.0
	for i in steps:
		var next := body.position + Vector2(0, moved + step_y)
		if not _body_is_free(next) or _goat_at(body, next) or _item_blocks_goat(next):
			break
		moved += step_y
	return moved


func _load_tuning() -> void:
	var config := ConfigFile.new()
	var error := config.load(TUNING_PATH)
	if error != OK:
		if error != ERR_FILE_NOT_FOUND:
			push_warning("Could not load tuning settings: %s" % error_string(error))
		return

	for field: String in TUNING_FLOORS:
		var saved: Variant = config.get_value(TUNING_SECTION, field, get(field))
		if (saved is float or saved is int) and is_finite(float(saved)):
			set(field, maxf(float(saved), TUNING_FLOORS[field]))
	var saved_level: Variant = config.get_value(TUNING_SECTION, "selected_level_filename", DEFAULT_LEVEL)
	if saved_level is String:
		level_filename = saved_level
	var saved_wind_speed: Variant = config.get_value(TUNING_SECTION, "wind_speed", wind_speed)
	if saved_wind_speed is int:
		wind_speed = clampi(saved_wind_speed, -wind_max, wind_max)
	for field: String in TUNING_FLAGS:
		var saved: Variant = config.get_value(TUNING_SECTION, field, get(field))
		if saved is bool:
			set(field, saved)
	var saved_leaf_count: Variant = config.get_value(TUNING_SECTION, "leaf_count", leaf_count)
	if saved_leaf_count is int:
		leaf_count = clampi(saved_leaf_count, 0, max_leaf_count)
	jump_maximum = maxf(jump_minimum, jump_maximum)
	fire_max_amount = maxf(fire_min_amount, fire_max_amount)


func _list_console_variables() -> PackedStringArray:
	var lines := PackedStringArray()
	for field: String in TUNING_FLOORS:
		lines.append("%s = %s" % [field, get(field)])
	lines.append("wind_speed = %s" % wind_speed)
	for field: String in TUNING_FLAGS:
		lines.append("%s = %s" % [field, get(field)])
	lines.append("leaf_count = %s" % leaf_count)
	lines.append("level_filename = " + level_filename)
	return lines


func _load_console_level(filename: String) -> String:
	var image := _read_level_image(filename)
	if image == null or image.is_empty():
		return "Could not load PNG from levels/: " + filename
	if image.get_size() != LEVEL_SIZE:
		return "Level PNG must be %d×%d pixels." % [LEVEL_SIZE.x, LEVEL_SIZE.y]

	var previous_level := level_filename
	level_filename = filename
	var error := _save_tuning()
	if error != OK:
		level_filename = previous_level
		return "Could not save level preference: " + error_string(error)

	_replace_arena.call_deferred(null)
	return ""


func _start_match(filename: String, selected: Dictionary[int, Dictionary]) -> String:
	var image := _read_level_image(filename)
	if image == null or image.is_empty():
		return "Could not load PNG from levels/: " + filename
	if image.get_size() != LEVEL_SIZE:
		return "Level PNG must be %d×%d pixels." % [LEVEL_SIZE.x, LEVEL_SIZE.y]

	var setup := MatchSetup.new()
	setup.filename = filename
	setup.image = image
	var team_ids := PackedInt32Array()
	var team_names := PackedStringArray()
	var team_counts := PackedInt32Array()
	var team_offsets := PackedInt32Array()
	var goat_count := 0
	var max_team_count := 0
	for team_id in selected:
		var roster: Dictionary = selected[team_id]
		var team_name: String = roster["name"]
		var names: PackedStringArray = roster["goats"]
		setup.rosters[team_id] = roster
		team_ids.append(team_id)
		team_names.append(team_name)
		team_counts.append(names.size())
		team_offsets.append(goat_count)
		goat_count += names.size()
		max_team_count = maxi(max_team_count, names.size())

	var palette := ConfigFile.new()
	var error := palette.load(TEAM_COLORS_PATH)
	if error != OK:
		return "Could not load team colors: " + error_string(error)
	var colors: Variant = palette.get_value("teams", "colors", PackedStringArray())
	if not (colors is PackedStringArray) or colors.is_empty():
		return "Team color list is empty or invalid."
	var shuffled_colors := Array(colors)
	shuffled_colors.shuffle()
	setup.colors = PackedStringArray(shuffled_colors)

	var grass_color := _prepare_level_image(image)
	setup.spawn_terrain = Terrain.from_image(image)
	setup.positions = _match_spawn_positions(image, setup.spawn_terrain, grass_color, goat_count)
	if setup.positions.size() < goat_count:
		return "Could not find safe spawn positions for %d goats." % goat_count
	# Each left-to-right group receives one goat per team that still has goats to place.
	setup.positions.sort_custom(func(a: Vector2, b: Vector2) -> bool:
		return a.x < b.x or (a.x == b.x and a.y < b.y))
	var sorted_positions := setup.positions.duplicate()
	var team_slots := range(selected.size())
	var position_index := 0
	for round_index in max_team_count:
		team_slots.shuffle()
		for slot in team_slots:
			if round_index < team_counts[slot]:
				setup.positions[team_offsets[slot] + round_index] = sorted_positions[position_index]
				position_index += 1

	var config := ConfigFile.new()
	config.set_value("match", "level", filename)
	config.set_value("match", "team_ids", team_ids)
	config.set_value("match", "team_names", team_names)
	config.set_value("match", "goats_per_team", team_counts)
	var temporary_path := ArenaConsole.REMATCH_PATH + ".tmp"
	error = config.save(temporary_path)
	if error == OK:
		error = DirAccess.rename_absolute(temporary_path, ArenaConsole.REMATCH_PATH)
	if error != OK:
		return "Could not save rematch settings: " + error_string(error)

	_replace_arena.call_deferred(setup)
	return ""


func _set_console_variable(field: String, value_text: String) -> String:
	if field == "wind_speed":
		if not value_text.is_valid_int():
			return "wind_speed expects a whole number."
		var speed := value_text.to_int()
		if speed < -wind_max or speed > wind_max:
			return "wind_speed must be between %s and %s." % [-wind_max, wind_max]
		_set_wind(speed)
		_save_tuning()
		return "wind_speed = %s" % wind_speed
	if field in TUNING_FLAGS:
		if value_text != "true" and value_text != "false":
			return "%s expects true or false." % field
		var previous_value: bool = get(field)
		set(field, value_text == "true")
		var error := _save_tuning()
		if error != OK:
			set(field, previous_value)
			return "Could not save %s: %s" % [field, error_string(error)]
		var message := "%s = %s" % [field, get(field)]
		if field == "unlimited_weapons":
			message += " (applies when the arena reloads)"
		return message
	if field == "leaf_count":
		if not value_text.is_valid_int():
			return "leaf_count expects a whole number."
		var count := value_text.to_int()
		if count < 0 or count > max_leaf_count:
			return "leaf_count must be between 0 and %s." % max_leaf_count
		leaf_count = count
		_apply_leaf_count()
		_save_tuning()
		return "leaf_count = %s" % leaf_count
	if not TUNING_FLOORS.has(field):
		return "Unknown variable: " + field
	if not value_text.is_valid_float() or not is_finite(value_text.to_float()):
		return "%s expects a finite number." % field

	var value := value_text.to_float()
	var minimum: float = TUNING_FLOORS[field]
	var maximum := INF
	match field:
		"jump_minimum":
			maximum = jump_maximum
		"jump_maximum":
			minimum = jump_minimum
		"fire_min_amount":
			maximum = fire_max_amount
		"fire_max_amount":
			minimum = fire_min_amount
	if value < minimum:
		return "%s must be at least %s." % [field, minimum]
	if value > maximum:
		return "%s must be at most %s." % [field, maximum]

	set(field, value)
	_save_tuning()
	return "%s = %s" % [field, get(field)]


func _reload_level() -> void:
	_replace_arena(_match_setup)


func _replace_arena(setup: MatchSetup) -> void:
	_next_match = setup
	var error := get_tree().reload_current_scene()
	if error != OK:
		_next_match = null
		console.show_message("Could not reload arena: " + error_string(error))


func _save_tuning() -> Error:
	var config := ConfigFile.new()
	for key: String in TUNING_FLOORS:
		config.set_value(TUNING_SECTION, key, get(key))
	config.set_value(TUNING_SECTION, "selected_level_filename", level_filename)
	config.set_value(TUNING_SECTION, "wind_speed", wind_speed)
	for key: String in TUNING_FLAGS:
		config.set_value(TUNING_SECTION, key, get(key))
	config.set_value(TUNING_SECTION, "leaf_count", leaf_count)
	var error := config.save(TUNING_PATH)
	if error != OK:
		push_warning("Could not save tuning settings: %s" % error_string(error))
	return error


func _walk_direction() -> float:
	if match_camera_intro or not _can_move_on_turn():
		return 0.0
	if _rocket_burst_blocks_movement() or grapple_attached or not _can_use_ground_controls() or console.visible or Time.get_ticks_msec() < walk_start_msec:
		return 0.0
	return Input.get_axis(&"walk_left", &"walk_right")


func _process(delta: float) -> void:
	if grapple_line.visible:
		var row := hook.frame_coords.y
		if row > 0:
			hook_animation_elapsed += delta
			row = maxi(0, hook.vframes - 1 - floori(hook_animation_elapsed / HOOK_FRAME_DURATION))
		var outward := _hook_rope_direction()
		var column := hook.frame_coords.x if outward.is_zero_approx() else _hook_angle_column(outward)
		hook.frame_coords = Vector2i(column, row)
	_update_weapon_label()
	_update_match_status()
	if active_goat == null:
		if is_instance_valid(active_goat_arrow):
			active_goat_arrow.queue_free()
		offscreen_arrow.hide()
		return
	var screen := get_viewport_rect()
	var goat_to_screen := active_goat.get_global_transform_with_canvas()
	if is_instance_valid(active_goat_arrow):
		active_goat_arrow.position = goat_to_screen * ACTIVE_GOAT_ARROW_OFFSET
	var body_on_screen := goat_to_screen * Rect2(active_goat.bitmap_body_rect())
	if screen.intersects(body_on_screen):
		offscreen_arrow.hide()
		return

	var angle := PI * 0.5 if body_on_screen.end.x <= screen.position.x else -PI * 0.5
	if body_on_screen.end.y <= screen.position.y:
		angle = PI
	elif body_on_screen.position.y >= screen.end.y:
		angle = 0.0
	var sprite_rect := offscreen_arrow.get_rect()
	var half_sprite := sprite_rect.position.abs().max(sprite_rect.end.abs()) * offscreen_arrow.scale
	var rotated_half_size := half_sprite.rotated(angle).abs().ceil()
	var inset := Vector2.ONE * OFFSCREEN_ARROW_MARGIN + rotated_half_size
	var minimum := screen.position + inset
	var maximum := screen.end - inset
	if minimum.x > maximum.x or minimum.y > maximum.y:
		offscreen_arrow.hide()
		return

	offscreen_arrow.position = body_on_screen.get_center().clamp(minimum, maximum)
	offscreen_arrow.rotation = angle
	offscreen_arrow.show()


func _physics_process(delta: float) -> void:
	if grapple_attached and not is_same(grapple_target, null):
		if not is_instance_valid(grapple_target) or grapple_target.is_queued_for_deletion():
			_disconnect_grapple()
		else:
			grapple_anchor = grapple_target.to_global(grapple_target_offset)
			var pixel := Vector2i(terrain_view.to_local(grapple_anchor).floor())
			if pixel != grapple_end_pixel:
				grapple_end_pixel = pixel
				grapple_line.queue_redraw()
	while not pending_item_blasts.is_empty():
		var blast: Callable = pending_item_blasts.pop_front()
		blast.call()
	# Place goats on the changed terrain after all chained death blasts resolve.
	for target in pending_goat_respawns:
		_respawn_goat(target)
		target.health = 100
		target.status = Goat.Status.ALIVE
		target.get_hurtbox().collision_layer = GoatHurtbox.COLLISION_MASK
		target.show()
		if target == active_goat_to_respawn and active_goat == null:
			_switch_active_goat(target)
	pending_goat_respawns.clear()
	active_goat_to_respawn = null
	var previous_goat_position := active_goat.global_position if active_goat != null else Vector2.ZERO
	var direction := 0.0 if active_goat == null or selecting_target else _walk_direction()
	if selecting_target and not console.visible:
		var movement := Input.get_vector(&"walk_left", &"walk_right", &"aim_up", &"aim_down")
		target_marker.position = (target_marker.position + movement * TARGET_CURSOR_SPEED * delta).clamp(
			arena_bounds.position, arena_bounds.end - Vector2.ONE
		)
	var fallen_goats: Array[Goat] = []
	for target in goats:
		target.grapple_bounce_cooldown = maxf(0.0, target.grapple_bounce_cooldown - delta)
		if target == dragged_goat or target.status == Goat.Status.DEAD:
			continue
		if grapple_attached and target == active_goat:
			_step_grapple(delta)
		else:
			_step_goat(target, delta, direction if target == active_goat else 0.0)
		if _match_setup != null and _is_goat_out_of_bounds(target):
			fallen_goats.append(target)
	# Defeating a goat removes it from the arena roster.
	for target in fallen_goats:
		_defeat_fallen_goat(target)
	_step_match_turn(delta)
	if active_goat == null:
		if laser_line.visible:
			_step_laser(delta)
		return
	if not camera_follow_armed and (grapple_attached or not is_zero_approx(direction) or active_goat.jump_launch_speed > 0.0):
		camera_follow_armed = true
		camera_follow_origin = terrain_view.to_local(previous_goat_position)
	if camera_follows_goat:
		if not camera_goat_transition.is_running():
			_set_camera_target(active_goat.global_position)
	elif camera_follow_armed and active_goat.global_position != previous_goat_position \
			and Time.get_ticks_msec() - last_manual_camera_msec >= CAMERA_FOLLOW_IDLE_MSEC:
		var displacement := (terrain_view.to_local(active_goat.global_position) - camera_follow_origin).abs()
		if displacement.x >= CAMERA_FOLLOW_MOVE_PIXELS or displacement.y >= CAMERA_FOLLOW_MOVE_PIXELS:
			_pan_camera_to_active_goat()
	var can_aim := (
		not match_camera_intro and _can_use_weapons() and not selecting_target
		and active_goat.mode not in [Goat.Mode.GOAT_ONLY, Goat.Mode.AIRSTRIKE, Goat.Mode.TURRET, Goat.Mode.MINES]
		and _can_control_movement()
		and is_zero_approx(direction)
	)
	if can_aim and rocket_burst == null and not hook_flying and not grapple_attached and not console.visible:
		var elevation := Input.get_axis(&"aim_down", &"aim_up")
		active_goat.aim_degrees = clampf(active_goat.aim_degrees + elevation * aim_speed * delta, -90.0, 90.0)

	active_goat.update_aim_pose(can_aim or grapple_attached, active_goat.aim_degrees, cursor_distance)
	if hook_flying:
		_step_hook(delta)
	if grapple_attached:
		hook.global_position = grapple_anchor
		var start_pixel := Vector2i(terrain_view.to_local(active_goat.muzzle_tip_position()).floor())
		if start_pixel != grapple_start_pixel:
			grapple_start_pixel = start_pixel
			grapple_line.queue_redraw()
	if laser_line.visible:
		_step_laser(delta)
	_update_shot_charge(delta)
	_update_charge_meters()


func _update_charge_meters() -> void:
	if not Input.is_action_pressed(&"charge_jump"):
		jump_unavailable = false
	active_goat.update_jump_meter(
		is_charging_jump and not jump_released, jump_charge / jump_charge_time, jump_unavailable
	)
	active_goat.update_shot_meter(is_charging_shot, shot_charge / fire_charge_time)


func _clear_target() -> void:
	selecting_target = false
	if target_marker != null:
		target_marker.queue_free()
		target_marker = null


func _can_use_weapons() -> bool:
	return turn_phase == TurnPhase.PRACTICE or turn_phase == TurnPhase.MOVE


func _can_move_on_turn() -> bool:
	return _can_use_weapons() or turn_phase == TurnPhase.RETREAT


func _rocket_burst_blocks_movement() -> bool:
	return turn_phase == TurnPhase.PRACTICE and rocket_burst != null


func _next_match_goat() -> Goat:
	var team: Team = team_turn_order.pop_front()
	team_turn_order.push_back(team)
	var next_goat: Goat = team.goats.pop_front()
	team.goats.push_back(next_goat)
	return next_goat


func _begin_retreat() -> void:
	if turn_phase != TurnPhase.MOVE:
		return
	cannon_followup_pending = false
	turn_phase = TurnPhase.RETREAT
	retreat_remaining = RETREAT_SECONDS
	active_goat.mode = Goat.Mode.GOAT_ONLY
	_update_weapon_selection()


func _begin_turn_wait() -> void:
	turn_phase = TurnPhase.WAIT
	retreat_remaining = 0.0
	turn_settle_elapsed = 0.0
	cannon_followup_pending = false
	if active_goat != null:
		_clear_target()
		_cancel_jump()
		jump_unavailable = false
		is_charging_shot = false
		shot_released = false
		active_goat.mode = Goat.Mode.GOAT_ONLY
		_update_charge_meters()
		_update_weapon_selection()


func _step_match_turn(delta: float) -> void:
	match turn_phase:
		TurnPhase.RETREAT:
			retreat_remaining = maxf(0.0, retreat_remaining - delta)
			if is_zero_approx(retreat_remaining):
				_begin_turn_wait()
		TurnPhase.WAIT:
			if _arena_has_settled(delta):
				turn_phase = TurnPhase.DAMAGE
				if active_goat != null:
					_reset_pointer_gesture()
					_switch_active_goat(null)
		TurnPhase.DAMAGE:
			_step_damage_review(delta)


func _arena_has_settled(delta: float) -> bool:
	# Child weapons and items can start another reaction after the arena's physics callback.
	if not _turn_simulation_finished():
		turn_settle_elapsed = 0.0
		return false
	turn_settle_elapsed += delta
	return turn_settle_elapsed >= TURN_SETTLE_SECONDS


func _turn_simulation_finished() -> bool:
	if not _shot_simulation_finished() or outstanding_turret_bullets > 0:
		return false
	for target in goats:
		if target.health > 0 and (target.is_bouncing or not _is_grounded(target) or not target.velocity.is_zero_approx()):
			return false
	for item: LevelItem in get_tree().get_nodes_in_group(&"level_items"):
		if item is ProximityMine and item.is_resolving():
			return false
		if item is TurretHurtbox and item.get_parent().is_resolving_shots():
			return false
		if item.fall_speed > 0.0:
			return false
	return true


func _step_damage_review(delta: float) -> void:
	if damage_display_remaining > 0.0:
		damage_display_remaining = maxf(0.0, damage_display_remaining - delta)
		if is_zero_approx(damage_display_remaining):
			damage_display_remaining = 0.0
		var progress := 1.0 - damage_display_remaining / DAMAGE_DISPLAY_SECONDS
		damage_goat.set_displayed_health(lerpf(damage_start_health, damage_goat.health, progress))
		$Nameplates.damage_progress = progress
		if damage_display_remaining == 0.0:
			$Nameplates.hide_damage()
			if damage_goat.health == 0:
				_remove_dead_goat(damage_goat)
				_begin_turn_wait()
			damage_goat = null
		return
	if not _arena_has_settled(delta):
		return
	if damage_goat != null:
		if not camera_goat_transition.is_running():
			_set_camera_target(damage_goat.global_position)
			var amount := pending_goat_damage[damage_goat]
			pending_goat_damage.erase(damage_goat)
			damage_start_health = damage_goat.health
			damage_goat.health -= amount
			damage_goat.set_displayed_health(damage_start_health)
			$Nameplates.show_damage(damage_goat, amount)
			damage_display_remaining = DAMAGE_DISPLAY_SECONDS
	elif pending_goat_damage.is_empty():
		if team_turn_order.size() <= 1:
			turn_phase = TurnPhase.FINISHED
		else:
			turn_phase = TurnPhase.MOVE
			advance_weapon_turn()
			_switch_active_goat(_next_match_goat())
	else:
		damage_goat = pending_goat_damage.keys().front()
		_pan_camera_to_goat(damage_goat)


func _update_match_status() -> void:
	match turn_phase:
		TurnPhase.PRACTICE:
			return
		TurnPhase.MOVE:
			var turn_label := "%s · %s" % [teams[active_goat.team_id].team_name, active_goat.goat_name]
			if cannon_followup_pending:
				turn_label += " · Cannon shot 2 of 2"
			match_status_label.text = turn_label
		TurnPhase.RETREAT:
			match_status_label.text = "Retreat  %ds" % ceili(retreat_remaining)
		TurnPhase.WAIT:
			match_status_label.text = "Waiting for the arena to settle"
		TurnPhase.DAMAGE:
			match_status_label.hide()
			return
		TurnPhase.FINISHED:
			match_status_label.text = "Draw" if team_turn_order.is_empty() else "%s wins" % team_turn_order[0].team_name
	match_status_label.show()


func _cycle_goat(step: int) -> void:
	if turn_phase != TurnPhase.PRACTICE:
		return
	var living_goats := goats.filter(func(goat: Goat) -> bool: return goat.status != Goat.Status.DEAD)
	if living_goats.is_empty():
		return
	var index := living_goats.find(active_goat)
	if index < 0 and step < 0:
		index = 0
	var next_goat: Goat = living_goats[wrapi(index + step, 0, living_goats.size())]
	if next_goat != active_goat:
		_switch_active_goat(next_goat)


func _switch_active_goat(next_goat: Goat) -> void:
	_clear_target()
	_cancel_jump()
	jump_unavailable = false
	is_charging_shot = false
	shot_released = false
	walk_start_msec = 0
	if active_goat != null:
		_update_charge_meters()
		active_goat.update_aim_pose(false, active_goat.aim_degrees, cursor_distance)
		_disconnect_grapple()
		if active_goat.status == Goat.Status.ACTIVE:
			active_goat.status = Goat.Status.ALIVE
	active_goat = next_goat
	$Nameplates.active_goat = active_goat
	_update_weapon_selection()
	if active_goat == null:
		_cancel_goat_camera_transition()
		camera_follows_goat = false
		camera_follow_armed = false
		return
	if active_goat.status == Goat.Status.ALIVE:
		active_goat.status = Goat.Status.ACTIVE
	_show_active_goat_arrow()
	_pan_camera_to_active_goat()


func _on_goat_died(target: Goat) -> void:
	if target != damage_goat:
		_remove_dead_goat(target)


func _defeat_fallen_goat(target: Goat) -> void:
	if target == damage_goat:
		if damage_display_remaining > 0.0:
			$Nameplates.hide_damage()
			damage_display_remaining = 0.0
		damage_goat = null
		_cancel_goat_camera_transition()
	var was_active := target == active_goat
	target.health = 0
	if _can_move_on_turn() and (was_active or team_turn_order.size() <= 1):
		_begin_turn_wait()


func _remove_dead_goat(target: Goat) -> void:
	if target == dragged_goat:
		dragged_goat = null
	var hurtbox := target.get_hurtbox()
	if not _is_goat_out_of_bounds(target):
		_queue_item_blast(
			hurtbox.collider.global_position, GOAT_DEATH_BLAST_DAMAGE, ROCKET_BLAST_RADIUS, ROCKET_EXPLOSION_SCALE
		)
	_interrupt_rocket_burst(target)
	if opening_nameplate_goat == target:
		opening_nameplate_goat = null
	if target == active_goat:
		if _match_setup == null:
			active_goat_to_respawn = target
		_switch_active_goat(null)
	elif grapple_target == hurtbox:
		_disconnect_grapple()
	hurtbox.collision_layer = 0
	target.hide()
	target.nameplate.hide()
	if _match_setup == null:
		pending_goat_respawns.append(target)
	else:
		pending_goat_damage.erase(target)
		goats.erase(target)
		var team := teams[target.team_id]
		team.goats.erase(target)
		if team.goats.is_empty():
			team_turn_order.erase(team)
		target.queue_free()


func _show_active_goat_arrow() -> void:
	if is_instance_valid(active_goat_arrow):
		active_goat_arrow.queue_free()

	var arrow := Sprite2D.new()
	arrow.texture = ACTIVE_GOAT_ARROW_TEXTURE
	arrow.hframes = roundi(arrow.texture.get_width() / float(arrow.texture.get_height()))
	arrow.position = active_goat.get_global_transform_with_canvas() * ACTIVE_GOAT_ARROW_OFFSET
	arrow.scale = Vector2(4, 4)
	arrow.z_index = 1
	arrow.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	$GoatIndicator.add_child(arrow)
	active_goat_arrow = arrow

	var animation := arrow.create_tween()
	for frame in range(1, arrow.hframes):
		animation.tween_interval(ACTIVE_GOAT_ARROW_FRAME_SECONDS)
		animation.tween_callback(arrow.set_frame.bind(frame))
	animation.tween_interval(ACTIVE_GOAT_ARROW_FRAME_SECONDS)
	animation.tween_callback(arrow.queue_free)


func _on_goat_mode_changed(target: Goat) -> void:
	if target != active_goat:
		return
	_clear_target()
	if target.mode != Goat.Mode.GRAPPLE:
		_disconnect_grapple()
	if target.mode != Goat.Mode.LASER and _match_setup == null:
		laser_line.hide()
	walk_start_msec = 0
	is_charging_shot = false
	shot_released = false
	if not _mode_allows_jump():
		_cancel_jump()
	_update_charge_meters()
	_update_weapon_selection()


func _input(event: InputEvent) -> void:
	if console.visible:
		return
	for action: StringName in MODE_SELECTION_ACTIONS:
		if event.is_action_pressed(action):
			_select_equipment(MODE_SELECTION_ACTIONS[action])
			get_viewport().set_input_as_handled()
			return
	if active_goat != null and not _can_use_ground_controls():
		return
	if event.is_action(&"reload_level"):
		if event.is_action_pressed(&"reload_level"):
			_reload_level.call_deferred()
		get_viewport().set_input_as_handled()
		return
	if match_camera_intro:
		return

	if event.is_action_pressed(&"cancel"):
		get_viewport().set_input_as_handled()
		get_tree().quit()
		return
	var select_previous := event.is_action_pressed(&"select_previous_goat")
	if select_previous or event.is_action_pressed(&"select_next_goat"):
		_cycle_goat(-1 if select_previous else 1)
		get_viewport().set_input_as_handled()
		return
	if active_goat == null or not _can_move_on_turn():
		return
	if event.is_action_pressed(&"cycle_mode"):
		if _can_use_weapons() and not grapple_attached and not hook_flying:
			for step in range(1, Goat.Mode.size()):
				var mode := ((active_goat.mode + step) % Goat.Mode.size()) as Goat.Mode
				if _is_weapon_available(mode):
					active_goat.mode = mode
					break
		get_viewport().set_input_as_handled()
		return
	var walk_left := event.is_action_pressed(&"walk_left")
	if not selecting_target and (walk_left or event.is_action_pressed(&"walk_right")) \
			and not _rocket_burst_blocks_movement() and not grapple_attached and _can_control_movement() and not is_charging_jump:
		var direction := -1.0 if walk_left else 1.0
		if active_goat.mode not in [Goat.Mode.GOAT_ONLY, Goat.Mode.GRAPPLE] and direction != facing:
			walk_start_msec = Time.get_ticks_msec() + WALK_HOLD_MSEC
		else:
			walk_start_msec = 0
		facing = direction


func _select_equipment(mode: Goat.Mode) -> void:
	if active_goat == null or console.visible or match_camera_intro or not _can_use_weapons() or not _is_weapon_available(mode):
		return
	if grapple_attached or hook_flying:
		if mode == Goat.Mode.GRAPPLE:
			_disconnect_grapple()
		elif mode == Goat.Mode.GOAT_ONLY and not _is_weapon_available(Goat.Mode.GRAPPLE):
			# Goat Only can release the final hook after its weapon button is disabled.
			active_goat.mode = Goat.Mode.GOAT_ONLY
		return
	if not _can_use_ground_controls():
		return
	if mode == Goat.Mode.GOAT_ONLY:
		if active_goat.mode != Goat.Mode.GOAT_ONLY or _is_weapon_available(active_goat.last_weapon_mode):
			active_goat.toggle_goat_mode()
		return
	if mode == active_goat.mode:
		match mode:
			Goat.Mode.GRENADE:
				grenade_fuse_seconds = wrapi(grenade_fuse_seconds + 1,
						Grenade.MIN_FUSE_SECONDS, Grenade.MAX_FUSE_SECONDS + 1)
				_update_weapon_selection()
			Goat.Mode.HOMING, Goat.Mode.AIRSTRIKE:
				_clear_target()
				is_charging_shot = false
				shot_released = false
	active_goat.mode = mode


func _handle_camera_input(event: InputEvent) -> void:
	if event.is_action(&"toggle_pause"):
		if event.is_action_pressed(&"toggle_pause"):
			_toggle_pause()
		get_viewport().set_input_as_handled()
		return
	if event.is_action(&"toggle_console"):
		if event.is_action_pressed(&"toggle_console"):
			_toggle_console()
		get_viewport().set_input_as_handled()
		return
	if event.is_action(&"toggle_mouse_capture"):
		if event.is_action_pressed(&"toggle_mouse_capture"):
			mouse_unlocked = Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
			_update_mouse_mode(false)
		get_viewport().set_input_as_handled()
		return
	if console.visible:
		if event.is_action_pressed(&"cancel"):
			_toggle_console()
			get_viewport().set_input_as_handled()
			return
		if event.is_action_pressed(&"console_history_previous", true) and console.recall_previous_command():
			get_viewport().set_input_as_handled()
			return
		# Let the focused console field edit text while paused camera mouse controls remain available.
		if not get_tree().paused or not (event is InputEventMouse):
			return
	if not console.visible and (get_tree().paused or frame_step_started or frame_advance_playing) \
			and event.is_action(&"advance_frame"):
		if event.is_action_released(&"advance_frame"):
			_release_frame_advance()
		elif event.is_action_pressed(&"advance_frame") and frame_advance_hold_deadline_msec == 0 and not frame_advance_playing:
			pending_frame_steps += 1
			frame_advance_hold_deadline_msec = Time.get_ticks_msec() + FRAME_ADVANCE_HOLD_MSEC
		get_viewport().set_input_as_handled()
		return
	if not match_camera_intro and not console.visible and event.is_action_pressed(&"names"):
		$Nameplates.cycle_size()
		get_viewport().set_input_as_handled()
		return
	if active_goat != null and not _can_use_ground_controls() and not (
			event is InputEventMouseMotion
			or event.is_action(&"arena_pointer")
			or (grapple_attached and event.is_action(&"charge_jump"))
			or ((grapple_attached or hook_flying) and (
				event.is_action(&"select_grapple")
				or event.is_action(&"select_goat_mode")
				or event.is_action(&"camera_zoom_in")
				or event.is_action(&"camera_zoom_out")
			))
	):
		get_viewport().set_input_as_handled()
		return
	if match_camera_intro or turn_phase == TurnPhase.DAMAGE or (turn_phase == TurnPhase.WAIT and active_goat == null):
		if event.is_action(&"camera_zoom_in") or event.is_action(&"camera_zoom_out") \
				or event.is_action(&"arena_pointer"):
			get_viewport().set_input_as_handled()
		return
	# Handle zoom in both cursor modes before routing pointer input.
	var zoom_in := event.is_action_pressed(&"camera_zoom_in")
	if zoom_in or event.is_action_pressed(&"camera_zoom_out"):
		var anchor_offset := Vector2.ZERO
		if mouse_unlocked:
			anchor_offset = _pointer_position(event) - get_viewport_rect().get_center()
		_zoom_camera(1 if zoom_in else -1, anchor_offset)
		get_viewport().set_input_as_handled()
		return
	if mouse_unlocked:
		if pointer_press_position.is_finite() or (event.is_action_pressed(&"arena_pointer")
				and not _pointer_over_weapon_button(_pointer_position(event))):
			_handle_unlocked_pointer(event)
		return
	if event is InputEventMouseMotion and event.relative != Vector2.ZERO:
		_note_manual_camera_control()
		camera_target += event.relative * CAPTURED_MOUSE_SENSITIVITY / arena_camera.zoom
		_clamp_camera_position()
		get_viewport().set_input_as_handled()


func _toggle_pause() -> void:
	var tree := get_tree()
	tree.paused = not (tree.paused or frame_step_started or frame_advance_playing)
	pending_frame_steps = 0
	frame_step_started = false
	frame_advance_hold_deadline_msec = 0
	frame_advance_playing = false
	if not tree.paused:
		_cancel_released_charges()
	_update_mouse_mode()


func _release_frame_advance() -> void:
	frame_advance_hold_deadline_msec = 0
	if frame_advance_playing:
		frame_advance_playing = false
		get_tree().paused = true
		_update_mouse_mode()


func _advance_paused_simulation() -> void:
	if pending_frame_steps == 0:
		if frame_advance_hold_deadline_msec > 0 and Time.get_ticks_msec() >= frame_advance_hold_deadline_msec:
			frame_advance_hold_deadline_msec = 0
			frame_advance_playing = true
			get_tree().paused = false
			_cancel_released_charges()
		return
	# Skip any extra catch-up physics ticks before the idle frame.
	get_tree().paused = frame_step_started
	if not frame_step_started:
		frame_step_started = true
		_cancel_released_charges()


func _process_frame_step() -> void:
	if not frame_step_started:
		return
	var tree := get_tree()
	tree.paused = false
	# Defer the pause from an idle timer so idle processing, timers, and tweens finish.
	tree.create_timer(0.0).timeout.connect(_finish_frame_step, CONNECT_DEFERRED)


func _finish_frame_step() -> void:
	if frame_step_started:
		get_tree().paused = true
		frame_step_started = false
		pending_frame_steps -= 1


func _cancel_released_charges() -> void:
	# A release during pause cancels the charge instead of firing it.
	if not jump_released and not Input.is_action_pressed(&"charge_jump"):
		is_charging_jump = false
	if not shot_released and not Input.is_action_pressed(&"charge_weapon"):
		is_charging_shot = false


func _pointer_position(event: InputEvent) -> Vector2:
	if event is InputEventMouse:
		return event.position
	return get_viewport().get_mouse_position()


func _handle_unlocked_pointer(event: InputEvent) -> void:
	if event.is_action_pressed(&"arena_pointer"):
		if not pointer_press_position.is_finite():
			pointer_press_position = _pointer_position(event)
			if turn_phase == TurnPhase.PRACTICE and not get_tree().paused:
				# Keep the target from the press even if the nameplate moves before release.
				pointer_pressed_goat = $Nameplates.goat_at_screen_point(pointer_press_position)
				pointer_pressed_sprite_goat = _goat_sprite_at_pointer(pointer_press_position)
				if pointer_pressed_goat == null:
					pointer_pressed_goat = pointer_pressed_sprite_goat
		get_viewport().set_input_as_handled()
	elif event.is_action_released(&"arena_pointer"):
		if not Input.is_action_pressed(&"arena_pointer"):
			var pointer := _pointer_position(event)
			if dragged_goat != null:
				_move_dragged_goat(pointer)
			elif click_to_select_goat and not camera_dragging and not get_tree().paused \
					and is_instance_valid(pointer_pressed_goat) and pointer_pressed_goat.status != Goat.Status.DEAD \
					and pointer_pressed_goat != active_goat \
					and pointer.distance_to(pointer_press_position) < CAMERA_DRAG_THRESHOLD:
				_switch_active_goat(pointer_pressed_goat)
			_reset_pointer_gesture()
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and dragged_goat != null:
		_move_dragged_goat(event.position)
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and pointer_press_position.is_finite() \
			and Input.is_action_pressed(&"arena_pointer"):
		var motion: Vector2 = event.relative if camera_dragging else event.position - pointer_press_position
		if camera_dragging or motion.length() >= CAMERA_DRAG_THRESHOLD:
			if is_instance_valid(pointer_pressed_sprite_goat) \
					and pointer_pressed_sprite_goat.status != Goat.Status.DEAD and not get_tree().paused:
				_grab_goat(pointer_pressed_sprite_goat, pointer_press_position)
				_move_dragged_goat(event.position)
				get_viewport().set_input_as_handled()
				return
			camera_dragging = true
			if motion != Vector2.ZERO:
				_note_manual_camera_control()
				camera_target -= motion / arena_camera.zoom
				_clamp_camera_position()
		get_viewport().set_input_as_handled()


func _reset_pointer_gesture() -> void:
	_release_dragged_goat()
	pointer_press_position = Vector2.INF
	pointer_pressed_goat = null
	pointer_pressed_sprite_goat = null
	camera_dragging = false


func _goat_sprite_at_pointer(point: Vector2) -> Goat:
	if active_goat != null and active_goat.sprite_has_screen_point(point):
		return active_goat
	for index in range(goats.size() - 1, -1, -1):
		var target := goats[index]
		if target.sprite_has_screen_point(point):
			return target
	return null


func _grab_goat(target: Goat, point: Vector2) -> void:
	if target == active_goat:
		_disconnect_grapple()
		_cancel_jump()
		is_charging_shot = false
		shot_released = false
	dragged_goat = target
	target.velocity = Vector2.ZERO
	goat_drag_offset = target.position - _pointer_in_goat_container(point)
	_note_manual_camera_control()


func _pointer_in_goat_container(point: Vector2) -> Vector2:
	return goat_container.get_global_transform_with_canvas().affine_inverse() * point


func _move_dragged_goat(point: Vector2) -> void:
	var at := _pointer_in_goat_container(point) + goat_drag_offset
	if _body_is_free(at) and not _item_blocks_goat(at) and not _goat_at(dragged_goat, at):
		dragged_goat.position = at


func _release_dragged_goat() -> void:
	if dragged_goat != null:
		dragged_goat.velocity = Vector2.ZERO
		_reset_fall_state(dragged_goat)
		dragged_goat = null


func _spawn_dirt(at: Vector2, stamp: Texture2D, launch_velocity := Vector2.ZERO) -> void:
	var dirt := DirtDrop.new()
	dirt.texture = stamp
	_add_dirt_drop(dirt, at, launch_velocity)


func _add_dirt_drop(dirt: DirtDrop, at: Vector2, launch_velocity: Vector2) -> void:
	dirt.position = at
	dirt.velocity = launch_velocity / terrain_view.scale
	dirt.terrain_view = terrain_view
	dirt.gravity = DIRT_GRAVITY / terrain_view.scale.y
	dirt.max_spread_time = dirt_settle_time
	dirt.max_diagonal_steps = dirt_diagonal_steps
	dirt.deposited.connect(_lift_goats_after_deposit)
	dirt.tree_exited.connect(_on_dirt_drop_exited)
	active_dirt_drops += 1
	terrain_view.add_child(dirt)


func _on_dirt_drop_exited() -> void:
	active_dirt_drops -= 1


func _lift_goats_after_deposit(grains: Dictionary[Vector2i, Color]) -> void:
	for target in goats:
		var body := _bitmap_body_rect(target.position)
		for pixel: Vector2i in grains:
			if body.has_point(pixel) and terrain.is_solid(pixel.x, pixel.y):
				var clear_position := target.position + Vector2.UP
				while not _body_is_free(clear_position) or _item_blocks_goat(clear_position):
					clear_position.y -= 1.0
				target.position = clear_position
				target.velocity.y = minf(target.velocity.y, 0.0)
				if grapple_attached and target == active_goat:
					var pivot := _rope_pivot()
					var span := target.muzzle_tip_position() - pivot
					var remaining := GRAPPLE_RANGE - _pinned_length()
					if span.length() > remaining:
						var limited := target.position + (span.limit_length(remaining) - span)
						if not _body_is_free(limited) or _item_blocks_goat(limited):
							_disconnect_grapple()
							break
						target.position = limited
					grapple_length = _pinned_length() + target.muzzle_tip_position().distance_to(pivot)
				break


func _toggle_console() -> void:
	var is_open := not console.visible
	if is_open:
		_release_frame_advance()
		_cancel_jump()
		jump_unavailable = false
		is_charging_shot = false
		shot_released = false
	console.set_open(is_open)
	_update_mouse_mode()


func _unhandled_input(event: InputEvent) -> void:
	if match_camera_intro or console.visible or not _can_move_on_turn():
		return
	if active_goat != null and event.is_action(&"charge_jump"):
		if event.is_action_pressed(&"charge_jump"):
			jump_unavailable = _rocket_burst_blocks_movement()
			if not jump_unavailable and grapple_attached:
				jump_unavailable = not _bounce_on_grapple()
			elif not jump_unavailable:
				jump_unavailable = not _mode_allows_jump() or not _can_control_movement()
				if not jump_unavailable:
					_handle_jump_input(event)
		elif event.is_action_released(&"charge_jump") and not Input.is_action_pressed(&"charge_jump"):
			jump_unavailable = false
			if not _rocket_burst_blocks_movement() and _mode_allows_jump() and _can_use_ground_controls() and not grapple_attached:
				_handle_jump_input(event)
		_update_charge_meters()
		get_viewport().set_input_as_handled()
		return
	if not _can_use_weapons() or rocket_burst != null:
		return
	if (grapple_attached or hook_flying) and event.is_action(&"charge_weapon"):
		get_viewport().set_input_as_handled()
		return
	if not _can_use_ground_controls():
		return
	if event.is_action(&"charge_weapon") and not _is_weapon_available(active_goat.mode):
		get_viewport().set_input_as_handled()
		return
	if event.is_action(&"charge_weapon") and active_goat.mode in [Goat.Mode.HOMING, Goat.Mode.AIRSTRIKE] and (selecting_target or target_marker == null):
		if event.is_action_pressed(&"charge_weapon") and _shot_simulation_finished():
			if selecting_target:
				if active_goat.mode == Goat.Mode.AIRSTRIKE:
					_fire_airstrike(target_marker.position.x)
					_clear_target()
				else:
					selecting_target = false
			else:
				target_marker = Sprite2D.new()
				target_marker.texture = preload("res://sprites/cursor3.png")
				target_marker.position = to_local(active_goat.muzzle_tip_position() if active_goat.mode == Goat.Mode.AIRSTRIKE else active_goat.aim_cursor_position())
				target_marker.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				$TargetCursorLayer.add_child(target_marker)
				selecting_target = true
		get_viewport().set_input_as_handled()
	elif event.is_action(&"charge_weapon") and active_goat.mode == Goat.Mode.ROCKETS:
		if event.is_action_pressed(&"charge_weapon") and _shot_simulation_finished():
			_fire_rocket_burst()
		get_viewport().set_input_as_handled()
	elif event.is_action(&"charge_weapon") and active_goat.mode == Goat.Mode.CANNON:
		if event.is_action_pressed(&"charge_weapon") and _shot_simulation_finished():
			_fire_cannon()
		get_viewport().set_input_as_handled()
	elif event.is_action(&"charge_weapon") and active_goat.mode == Goat.Mode.LASER:
		if event.is_action_pressed(&"charge_weapon") and _shot_simulation_finished():
			_fire_laser()
		get_viewport().set_input_as_handled()
	elif event.is_action(&"charge_weapon") and active_goat.mode == Goat.Mode.TURRET:
		if event.is_action_pressed(&"charge_weapon") and _shot_simulation_finished():
			_fire_turret()
		get_viewport().set_input_as_handled()
	elif event.is_action(&"charge_weapon") and active_goat.mode == Goat.Mode.MINES:
		if event.is_action_pressed(&"charge_weapon") and _shot_simulation_finished():
			_fire_mine_burst()
		get_viewport().set_input_as_handled()
	elif event.is_action(&"charge_weapon") and active_goat.has_charge_weapon():
		if event.is_action_pressed(&"charge_weapon") and not is_charging_shot and _shot_simulation_finished():
			is_charging_shot = true
			shot_charge = 0.0
		elif event.is_action_released(&"charge_weapon") and not Input.is_action_pressed(&"charge_weapon") and is_charging_shot:
			shot_released = true
		get_viewport().set_input_as_handled()


func _bounce_on_grapple() -> bool:
	if active_goat.is_bouncing or active_goat == dragged_goat \
			or not is_zero_approx(active_goat.grapple_bounce_cooldown):
		return false
	# Swing collisions stop at the last clear substep, up to half a terrain cell away.
	var probe := maxf(0.25, terrain_view.scale.x * 0.5)
	var left_contact := _grapple_contact(active_goat.position + Vector2.LEFT * probe).x
	var right_contact := _grapple_contact(active_goat.position + Vector2.RIGHT * probe).x
	var wall_push := left_contact if left_contact > -right_contact else right_contact
	if absf(wall_push) <= 0.001:
		if not _is_grounded(active_goat):
			return false
		wall_push = 0.0
	var tangent := _rope_pivot().direction_to(active_goat.muzzle_tip_position()).orthogonal()
	if tangent == Vector2.ZERO:
		return false
	if wall_push != 0.0 and not is_zero_approx(tangent.x):
		if tangent.x * wall_push < 0.0:
			tangent = -tangent
	elif is_zero_approx(tangent.y):
		# Directly below the pivot, either side of the arc rises.
		var direction := Input.get_axis(&"walk_left", &"walk_right")
		if is_zero_approx(direction):
			direction = facing
		tangent = Vector2(direction, 0.0).normalized()
	elif tangent.y > 0.0:
		tangent = -tangent
	var gravity := active_goat.get_gravity().length() * gravity_scale
	var speed := sqrt(2.0 * gravity * GRAPPLE_BOUNCE_HEIGHT)
	active_goat.velocity = tangent * minf(speed, GRAPPLE_MAX_SPEED) * GRAPPLE_BOUNCE_STRENGTH
	active_goat.grapple_bounce_cooldown = GRAPPLE_BOUNCE_COOLDOWN
	return true


func _step_grapple(delta: float) -> void:
	var reel := Input.get_axis(&"aim_up", &"aim_down") if not console.visible else 0.0
	var steer := Input.get_axis(&"walk_left", &"walk_right") if not console.visible else 0.0
	var gravity := active_goat.get_gravity() * gravity_scale
	# Keep each sweep shorter than one terrain cell, even on a fast swing.
	var speed_bound := active_goat.velocity.length() + GRAPPLE_REEL_SPEED + (gravity.length() + GRAPPLE_SWING_ACCELERATION) * delta
	speed_bound = minf(speed_bound, GRAPPLE_MAX_SPEED)
	if reel < 0.0:
		speed_bound = GRAPPLE_MAX_SPEED
	var cell_size := minf(terrain_view.scale.x, terrain_view.scale.y)
	var steps := maxi(1, ceili(speed_bound * delta / (0.5 * cell_size)))
	var dt := delta / steps
	for i in steps:
		var grounded := _is_grounded(active_goat)
		var reel_speed := minf(reel, 0.0) if grounded else reel
		if grounded and is_zero_approx(reel_speed) and active_goat.velocity.length() < 1.0:
			break
		var origin := active_goat.muzzle_tip_position()
		var pivot := _rope_pivot()
		var pinned := _pinned_length()
		var free_length := maxf(0.0, grapple_length - pinned)
		var radial := pivot.direction_to(origin)
		if radial == Vector2.ZERO:
			radial = -active_goat.aim_direction()
		var tangent := radial.orthogonal()
		var speed := (active_goat.velocity + gravity * dt).dot(tangent)
		var length_now := clampf(free_length + reel_speed * GRAPPLE_REEL_SPEED * dt, minf(free_length, 1.0), GRAPPLE_RANGE - pinned)
		if not grounded:
			speed += steer * GRAPPLE_SWING_ACCELERATION * dt
			speed *= exp(-GRAPPLE_SWING_DRAG * dt)
		# Reeling and swinging share the same travel budget for this collision step.
		var radial_speed := (length_now - free_length) / dt
		var max_tangent := sqrt(maxf(0.0, GRAPPLE_MAX_SPEED ** 2 - radial_speed ** 2))
		speed = clampf(speed, -max_tangent, max_tangent)
		var turn_radius := sqrt(free_length * length_now)
		var next_radial := (radial * maxf(turn_radius, 0.001) + tangent * speed * dt).normalized()
		var motion := pivot + next_radial * length_now - origin
		var start := active_goat.position
		var candidate := start + motion
		# Resolve corners and slopes along their contact normals so the circle can slide.
		for iteration in 4:
			var correction := _grapple_contact(candidate)
			if correction.is_zero_approx():
				break
			# The ground-control probe reaches slightly below the feet. A goat
			# crossing that gap is still airborne until it actually hits terrain.
			var airborne := not grounded or _grapple_contact(start + Vector2.DOWN * 0.001).is_zero_approx()
			if airborne and (tangent * speed).dot(correction) < 0.0:
				# A taut rope leaves one direction of travel along the arc.
				# Rebound from the last clear position, keeping its rope length.
				active_goat.velocity = -tangent * speed * GRAPPLE_SWING_RESTITUTION
				return
			candidate += correction
		var next_origin := origin + (candidate - start)
		var reached := next_origin.distance_to(pivot)
		# Contact can limit reeling. Only accept a length within this step's reel travel.
		var shortest := minf(free_length, length_now)
		var longest := maxf(free_length, length_now)
		if not _grapple_contact(candidate).is_zero_approx() or reached < shortest - 0.001 or reached > longest + 0.001:
			active_goat.velocity = Vector2.ZERO
			break
		if _update_rope_contacts(pivot, origin, next_origin):
			continue
		active_goat.position = candidate
		var velocity := (candidate - start) / dt
		var new_length := clampf(reached, shortest, longest)
		if not grounded and new_length > 0.0 and new_length != free_length and candidate == start + motion:
			# Amplify the speed change from reeling around the current pivot.
			var end_tangent := pivot.direction_to(next_origin).orthogonal()
			var end_speed := speed * pow(free_length / new_length, GRAPPLE_REEL_MOMENTUM_EXPONENT)
			velocity += end_tangent * (end_speed - velocity.dot(end_tangent))
		active_goat.velocity = velocity.limit_length(GRAPPLE_MAX_SPEED)
		grapple_length = pinned + new_length


func _rope_pivot() -> Vector2:
	return grapple_anchor if grapple_bends.is_empty() else grapple_bends.back().joint


func _pinned_length() -> float:
	return 0.0 if grapple_bends.is_empty() else grapple_bends.back().pinned_length


func _update_rope_contacts(pivot: Vector2, origin: Vector2, next_origin: Vector2) -> bool:
	if origin == next_origin:
		return false
	var local_pivot := terrain_view.to_local(pivot)
	var old_span := terrain_view.to_local(origin) - local_pivot
	var new_span := terrain_view.to_local(next_origin) - local_pivot
	if not grapple_bends.is_empty():
		var last := grapple_bends.size() - 1
		var previous := grapple_anchor if last == 0 else grapple_bends[last - 1].joint
		var incoming := pivot - previous
		# Lift the last joint when the free rope swings back through the pinned run.
		if incoming.normalized().cross(next_origin - pivot) * grapple_bends[last].winding < -0.0001:
			var previous_local := terrain_view.to_local(previous)
			if not _rope_span_blocked(previous_local, local_pivot + old_span) and not _rope_span_blocked(previous_local, local_pivot + new_span):
				grapple_bends.pop_back()
				grapple_line.queue_redraw()
				return true

	var old_length := old_span.length()
	var new_length := new_span.length()
	var old_direction := old_span.normalized()
	var new_direction := new_span.normalized()
	var chunk_start := local_pivot
	var distance := 0.0
	while distance < new_length:
		distance = minf(distance + GRAPPLE_CHUNK_PIXELS, new_length)
		var joint := local_pivot + new_direction * distance
		var old_joint := local_pivot + old_direction * minf(distance, old_length)
		# Test the entire chunk and the path swept by its distal joint.
		if _rope_span_blocked(chunk_start, joint) or _rope_span_blocked(old_joint, joint):
			var winding := signf(old_span.cross(new_span))
			if distance < minf(old_length, new_length) - 0.001 and winding != 0.0:
				var bend := RopeBend.new()
				bend.joint = terrain_view.to_global(old_joint)
				bend.pinned_length = _pinned_length() + pivot.distance_to(bend.joint)
				bend.winding = winding
				grapple_bends.append(bend)
				grapple_line.queue_redraw()
			else:
				# The final partial chunk has no free joint beyond it.
				if hook_flying:
					hook_velocity = Vector2.ZERO
				else:
					active_goat.velocity = Vector2.ZERO
			return true
		chunk_start = joint
	return false


func _rope_span_blocked(from: Vector2, to: Vector2) -> bool:
	var motion := to - from
	if motion.length_squared() < 0.00000001:
		return false
	# The anchor can lie exactly on a solid cell's edge. Sample its outgoing side.
	var start := from + motion.limit_length(0.0005)
	return _terrain_hit_fraction(start, to - start) >= 0.0


func _grapple_contact(at: Vector2) -> Vector2:
	# Inscribe the circle at the feet so switching shapes keeps the same ground level.
	var radius := 0.5 * mini(goat_body.size.x, goat_body.size.y)
	var center := at + Vector2(goat_body.get_center().x, goat_body.end.y - radius)
	var cell := terrain_view.scale
	var first := Vector2i(((center - Vector2.ONE * radius) / cell).floor())
	var last := Vector2i(((center + Vector2.ONE * radius) / cell).floor())
	var correction := Vector2.ZERO
	for y in range(first.y, last.y + 1):
		for x in range(first.x, last.x + 1):
			if not terrain.is_solid(x, y):
				continue
			var hit := _circle_box_correction(center, radius, Rect2(Vector2(x, y) * cell, cell))
			if hit.length_squared() > correction.length_squared():
				correction = hit
	for item in solid_items:
		if item.is_queued_for_deletion():
			continue
		var hit := _circle_box_correction(center, radius, item.collision_bounds_in(self))
		if hit.length_squared() > correction.length_squared():
			correction = hit
	return correction


func _circle_box_correction(center: Vector2, radius: float, box: Rect2) -> Vector2:
	var offset := center - center.clamp(box.position, box.end)
	var distance := offset.length()
	if distance >= radius:
		return Vector2.ZERO
	return (offset / distance if distance > 0.0 else Vector2.UP) * (radius - distance)


func _standing_position_after_detach(body: Goat) -> Vector2:
	var at := body.position
	while true:
		# A swing can end between grid points. Clear the full standing footprint.
		var rect := _bitmap_body_rect(at, false)
		if terrain.rect_is_free(rect.position.x, rect.position.y, rect.size.x, rect.size.y) \
				and not _item_blocks_goat(at) and _goat_at(body, at) == null:
			break
		at.y -= 1.0
	return at


func _disconnect_grapple() -> void:
	if grapple_attached:
		active_goat.aim_locked = false
		# The standing rectangle can overlap a corner cleared by the circle.
		active_goat.position = _standing_position_after_detach(active_goat)
		active_goat.last_ground_position = active_goat.position
	grapple_attached = false
	grapple_target = null
	grapple_bends.clear()
	hook_flying = false
	grapple_line.hide()


func _fire_grapple(direction: Vector2, power: float) -> void:
	hook_flying = true
	grapple_length = GRAPPLE_RANGE
	grapple_anchor = active_goat.muzzle_tip_position()
	_spawn_trail_smoke(to_local(active_goat.grapple_smoke_position()), 1, 0.0)
	hook.global_position = grapple_anchor
	hook_velocity = direction * Projectile.DEFAULT_SPEED * power
	hook_animation_elapsed = 0.0
	hook.frame_coords = Vector2i(_hook_angle_column(hook.to_local(grapple_anchor + direction)), hook.vframes - 1)
	grapple_start_pixel = Vector2i(hook.position.floor())
	grapple_end_pixel = grapple_start_pixel
	grapple_line.show()
	grapple_line.queue_redraw()
	_consume_weapon_ammo(Goat.Mode.GRAPPLE)


func _hook_angle_column(direction: Vector2) -> int:
	return posmod(roundi(Vector2.UP.angle_to(direction) * hook.hframes / TAU), hook.hframes)


func _hook_rope_direction() -> Vector2:
	# The rope is stored from the muzzle in flight and from the hook once attached.
	for index in grapple_bends.size():
		var bend := grapple_bends[-1 - index if hook_flying else index]
		var outward := -hook.to_local(bend.joint)
		if not outward.is_zero_approx():
			return outward
	return -hook.to_local(active_goat.muzzle_tip_position())


# Reverse the stored path when changing which end of the rope is moving.
func _reverse_rope(anchor: Vector2) -> void:
	grapple_anchor = anchor
	grapple_bends.reverse()
	var previous := anchor
	var length := 0.0
	for bend in grapple_bends:
		length += previous.distance_to(bend.joint)
		bend.pinned_length = length
		bend.winding *= -1.0
		previous = bend.joint


func _step_hook(delta: float) -> void:
	var muzzle := active_goat.muzzle_tip_position()
	if muzzle != grapple_anchor:
		var old_muzzle := grapple_anchor
		_reverse_rope(hook.global_position)
		_update_rope_contacts(_rope_pivot(), old_muzzle, muzzle)
		_reverse_rope(muzzle)
	var gravity := active_goat.get_gravity() * gravity_scale
	var reel_speed := GRAPPLE_REEL_SPEED * Input.get_action_strength(&"aim_up") if not console.visible else 0.0
	var steps := maxi(1, ceili((hook_velocity.length() + reel_speed + gravity.length() * delta) * delta))
	var dt := delta / steps
	for step in steps:
		hook_velocity += gravity * dt
		var origin := hook.global_position
		var pivot := _rope_pivot()
		var pinned := _pinned_length()
		if reel_speed > 0.0:
			var deployed := pinned + pivot.distance_to(origin)
			grapple_length = maxf(pinned, minf(grapple_length, deployed) - reel_speed * dt)
		var available := maxf(0.0, grapple_length - pinned)
		var span := origin + hook_velocity * dt - pivot
		var end := pivot + span.limit_length(available)
		if span.length() >= available:
			var radial := span.normalized()
			hook_velocity -= radial * maxf(0.0, hook_velocity.dot(radial))
		if origin == end and available > 0.0 and reel_speed == 0.0:
			continue
		var fraction := _hook_hit_fraction(origin, end, reel_speed > 0.0)
		var reached := origin.lerp(end, fraction) if fraction >= 0.0 else end
		# The tip can enter the contact cell. Only test the rope up to its near side.
		var rope_end := reached.move_toward(origin, 0.001) if fraction >= 0.0 else reached
		if not (reel_speed > 0.0 and fraction >= 0.0) and _update_rope_contacts(pivot, origin, rope_end):
			grapple_target = null
			continue
		hook.global_position = reached
		if fraction >= 0.0:
			hook_flying = false
			grapple_attached = true
			_reverse_rope(reached)
			grapple_length = _pinned_length() + _rope_pivot().distance_to(muzzle)
			active_goat.aim_locked = true
			_cancel_jump()
			active_goat.velocity = Vector2.ZERO
			active_goat.update_walk_pose(false)
			break
		if available == 0.0:
			if grapple_bends.is_empty():
				_disconnect_grapple()
				return
			grapple_bends.pop_back()
	grapple_start_pixel = Vector2i(terrain_view.to_local(muzzle).floor())
	grapple_end_pixel = Vector2i(hook.position.floor())
	grapple_line.queue_redraw()


func _hook_hit_fraction(origin: Vector2, end: Vector2, retracting: bool) -> float:
	var terrain_origin := terrain_view.to_local(origin)
	var terrain_end := terrain_view.to_local(end)
	var motion := terrain_end - terrain_origin
	var hit_fraction := _terrain_hit_fraction(terrain_origin, motion)
	if retracting:
		# Sweep the prongs as well as the center so a one-pixel ledge can catch the hook.
		for y in range(-HOOK_CATCH_RADIUS, HOOK_CATCH_RADIUS + 1):
			for x in range(-HOOK_CATCH_RADIUS, HOOK_CATCH_RADIUS + 1):
				if hit_fraction == 0.0:
					return hit_fraction
				var fraction := _terrain_hit_fraction(terrain_origin + Vector2(x, y), motion)
				if fraction >= 0.0 and (hit_fraction < 0.0 or fraction < hit_fraction):
					hit_fraction = fraction
	if origin == end:
		return hit_fraction
	var ray := PhysicsRayQueryParameters2D.create(origin, end,
		GoatHurtbox.COLLISION_MASK | LevelItem.COLLISION_MASK, [active_goat.get_hurtbox().get_rid()])
	ray.collide_with_areas = true
	ray.collide_with_bodies = false
	ray.hit_from_inside = true
	var hit := get_world_2d().direct_space_state.intersect_ray(ray)
	if not hit.is_empty():
		var target_fraction := origin.distance_to(hit.position) / origin.distance_to(end)
		if hit_fraction < 0.0 or target_fraction <= hit_fraction:
			hit_fraction = target_fraction
			grapple_target = hit.collider
			grapple_target_offset = grapple_target.to_local(hit.position)
	return hit_fraction


func _draw_grapple_line() -> void:
	if grapple_bends.is_empty():
		_draw_pixel_span(grapple_line, grapple_start_pixel, grapple_end_pixel, ROPE_COLOR)
		return
	var from := grapple_start_pixel if hook_flying else grapple_end_pixel
	for bend in grapple_bends:
		var joint := Vector2i(terrain_view.to_local(bend.joint).floor())
		_draw_pixel_span(grapple_line, from, joint, ROPE_COLOR)
		from = joint
	_draw_pixel_span(grapple_line, from, grapple_end_pixel if hook_flying else grapple_start_pixel, ROPE_COLOR)


func _draw_pixel_span(line: Node2D, from: Vector2i, to: Vector2i, color: Color) -> void:
	# Each step fills one pixel on the terrain grid.
	var pixel := from
	var distance := (to - pixel).abs()
	var step := (to - pixel).sign()
	var error := distance.x - distance.y
	while true:
		line.draw_rect(Rect2(Vector2(pixel), Vector2.ONE), color)
		if pixel == to:
			break
		var doubled_error := 2 * error
		if doubled_error > -distance.y:
			error -= distance.y
			pixel.x += step.x
		if doubled_error < distance.x:
			error += distance.x
			pixel.y += step.y


func _terrain_hit_fraction(origin: Vector2, motion: Vector2) -> float:
	# Visit each bitmap cell in the order the shot enters it.
	var cell := Vector2i(origin.floor())
	var step := Vector2i(motion.sign())
	var edge_offset := Vector2i(maxi(step.x, 0), maxi(step.y, 0))

	var fraction := 0.0
	while fraction <= 1.0:
		if terrain.is_solid(cell.x, cell.y):
			return fraction
		var edge := cell + edge_offset
		var crossing_x := (edge.x - origin.x) / motion.x if step.x != 0 else INF
		var crossing_y := (edge.y - origin.y) / motion.y if step.y != 0 else INF
		fraction = minf(crossing_x, crossing_y)
		if crossing_x == fraction:
			cell.x += step.x
		if crossing_y == fraction:
			cell.y += step.y
	return -1.0


func _begin_match_camera_intro() -> void:
	var tree := get_tree()
	match_camera_intro = true
	$Nameplates.show_active_goat_hud = false
	opening_nameplate_goat = active_goat
	opening_nameplate_goat.set_nameplate_visible(true)
	camera_zoom_level = 2.0
	arena_camera.zoom = Vector2.ONE * camera_zoom_level
	_set_camera_target(active_goat.global_position)
	# Use wall-clock time so the scene-load frame does not shorten the hold.
	await tree.process_frame
	var hold_until := Time.get_ticks_msec() + MATCH_CAMERA_HOLD_MSEC
	while is_inside_tree() and Time.get_ticks_msec() < hold_until:
		await tree.process_frame
	if not is_inside_tree():
		return
	_zoom_camera(-1)
	await camera_zoom_transition.finished
	if not is_inside_tree():
		return
	await tree.create_timer(1.0).timeout
	if not is_inside_tree():
		return
	if is_instance_valid(opening_nameplate_goat) and active_goat == opening_nameplate_goat:
		opening_nameplate_goat.set_nameplate_visible(false)
	opening_nameplate_goat = null
	match_camera_intro = false
	$Nameplates.show_active_goat_hud = true


func _zoom_camera(amount: int, anchor_offset: Vector2 = Vector2.ZERO) -> void:
	# The half-scale stop sits below the whole-number zoom levels.
	var next_level := clampf(floorf(camera_zoom_level) + amount, CAMERA_MIN_ZOOM, camera_max_zoom)
	if next_level == camera_zoom_level:
		return
	_note_manual_camera_control()
	camera_zoom_level = next_level
	if camera_zoom_transition and camera_zoom_transition.is_valid():
		camera_zoom_transition.kill()

	var block_size: float = zoom_material.get_shader_parameter("block_size")
	zoom_pixelation.show()
	camera_zoom_transition = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	camera_zoom_transition.tween_method(_apply_camera_zoom.bind(anchor_offset),
			arena_camera.zoom.x, camera_zoom_level, ZOOM_TRANSITION_SECONDS) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	camera_zoom_transition.parallel().tween_method(_set_zoom_block_size,
			block_size, ZOOM_PEAK_BLOCK_SIZE, ZOOM_TRANSITION_SECONDS * 0.5)
	camera_zoom_transition.parallel().tween_method(_set_zoom_block_size,
			ZOOM_PEAK_BLOCK_SIZE, 1.0, ZOOM_TRANSITION_SECONDS * 0.5) \
			.set_delay(ZOOM_TRANSITION_SECONDS * 0.5)
	camera_zoom_transition.tween_callback(zoom_pixelation.hide)


func _apply_camera_zoom(zoom_level: float, anchor_offset: Vector2) -> void:
	last_manual_camera_msec = Time.get_ticks_msec()
	if active_goat != null and not camera_follows_goat:
		camera_follow_origin = terrain_view.to_local(active_goat.global_position)
	var previous_zoom := arena_camera.zoom.x
	# Keep the same world point under the screen anchor across the zoom step.
	camera_target += anchor_offset / previous_zoom - anchor_offset / zoom_level
	if match_camera_intro and active_goat != null:
		camera_target = active_goat.global_position
	arena_camera.zoom = Vector2.ONE * zoom_level
	_clamp_camera_position()


func _set_zoom_block_size(block_size: float) -> void:
	zoom_material.set_shader_parameter("block_size", block_size)


func _update_mouse_mode(show_console_cursor: bool = true) -> void:
	_reset_pointer_gesture()
	var cursor_visible := mouse_unlocked or (show_console_cursor and console.visible)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if cursor_visible else Input.MOUSE_MODE_CAPTURED


func _pan_camera_to_active_goat() -> void:
	if match_camera_intro:
		return
	camera_follows_goat = true
	_pan_camera_to_goat(active_goat)


func _pan_camera_to_goat(target: Goat) -> void:
	_cancel_goat_camera_transition()
	camera_goat_transition = create_tween()
	camera_goat_transition.tween_method(_interpolate_goat_camera.bind(camera_target, target),
			0.0, 1.0, GOAT_SWITCH_CAMERA_SECONDS) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _interpolate_goat_camera(weight: float, start: Vector2, target: Goat) -> void:
	_set_camera_target(start.lerp(_camera_target_in_bounds(target.global_position), weight))


func _note_manual_camera_control() -> void:
	last_manual_camera_msec = Time.get_ticks_msec()
	if active_goat != null:
		camera_follow_origin = terrain_view.to_local(active_goat.global_position)
		camera_follow_armed = true
	camera_follows_goat = false
	_cancel_goat_camera_transition()


func _cancel_goat_camera_transition() -> void:
	if camera_goat_transition and camera_goat_transition.is_valid():
		camera_goat_transition.kill()


func _set_camera_target(target: Vector2) -> void:
	camera_target = target
	_clamp_camera_position()


func _camera_target_in_bounds(target: Vector2) -> Vector2:
	var half_view := (get_viewport_rect().size * 0.5 / arena_camera.zoom).min(arena_bounds.size * 0.5)
	return target.clamp(arena_bounds.position + half_view, arena_bounds.end - half_view)


func _clamp_camera_position() -> void:
	var half_view_pixels := get_viewport_rect().size * 0.5
	var camera_zoom := arena_camera.zoom
	camera_target = _camera_target_in_bounds(camera_target)
	# Snap the viewport origin to a render pixel without discarding small mouse movements.
	var origin_pixels := (camera_target * camera_zoom - half_view_pixels).round()
	arena_camera.position = (origin_pixels + half_view_pixels) / camera_zoom
	arena_camera.limit_enabled = true
	_update_camera_parallax()


func _update_camera_parallax() -> void:
	var camera_offset := arena_camera.position - arena_bounds.get_center()
	background.position = arena_bounds.position + camera_offset * 0.5
	for layer in sky_layers:
		layer.update_parallax(camera_offset)


func _shake_camera() -> void:
	if camera_shake and camera_shake.is_valid():
		camera_shake.kill()
	_apply_camera_shake(0.0)
	camera_shake = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	camera_shake.tween_method(_apply_camera_shake, 0.0, 1.0, EXPLOSION_SHAKE_DURATION)


func _apply_camera_shake(progress: float) -> void:
	var strength := EXPLOSION_SHAKE_PIXELS * camera_zoom_level * (1.0 - progress) ** 2
	var motion := Vector2(cos(progress * TAU * 2.0), sin(progress * TAU * 1.0)) * strength
	arena_camera.offset = camera_rest_offset + motion.round() / arena_camera.zoom


func _update_shot_charge(delta: float) -> void:
	if not _can_use_weapons() or not _can_use_ground_controls() or not _is_weapon_available(active_goat.mode) or not _shot_simulation_finished():
		is_charging_shot = false
		shot_released = false
		return
	if not is_charging_shot:
		return
	if not shot_released and shot_charge < fire_charge_time:
		shot_charge = minf(shot_charge + delta, fire_charge_time)
		if is_equal_approx(shot_charge, fire_charge_time):
			shot_charge = fire_charge_time
		# Show the full meter for a physics tick before the automatic shot.
		return

	var charge_ratio := minf(shot_charge / fire_charge_time, 1.0)
	var power := lerpf(fire_min_amount, fire_max_amount, charge_ratio)
	var direction := active_goat.aim_direction()
	if active_goat.mode == Goat.Mode.GRAPPLE:
		var grapple_power := lerpf(fire_min_amount, fire_max_amount * GRAPPLE_FULL_CHARGE_SPEED_MULTIPLIER, charge_ratio)
		_fire_grapple(direction, grapple_power)
	elif active_goat.mode == Goat.Mode.DIRT:
		_fire_dirt(direction, power)
	else:
		_fire_projectile(direction, power)
	is_charging_shot = false
	shot_released = false


func _fire_turret() -> void:
	var carried_turret := active_goat.release_turret()
	if carried_turret == null:
		return
	var landing_target := active_goat.to_global(Vector2(
		goat_body.get_center().x + facing * TURRET_PLACEMENT_DISTANCE, goat_body.end.y
	))
	launched_turret = TURRET.instantiate() as Turret
	launched_turret.destroyed.connect(_queue_item_blast.bind(
		TURRET_BLAST_DAMAGE, ROCKET_BLAST_RADIUS, ROCKET_EXPLOSION_SCALE
	))
	launched_turret.shot_requested.connect(_fire_turret_bullet.bind(launched_turret))
	terrain_view.add_child(launched_turret)
	launched_turret.launch(carried_turret.global_transform, landing_target)
	var sprite_bounds := carried_turret.get_rect()
	var base_center := carried_turret.to_global(Vector2(sprite_bounds.get_center().x, sprite_bounds.end.y))
	_spawn_trail_smoke(to_local(base_center), 0, 0.0)
	_consume_weapon_ammo(Goat.Mode.TURRET)
	_begin_retreat()


func _fire_dirt(direction: Vector2, power: float) -> void:
	var dirt := DIRT_PROJECTILE.instantiate() as DirtDrop
	dirt.solid_items = solid_items
	var muzzle_tip := terrain_view.to_local(active_goat.muzzle_tip_position())
	var muzzle_base := terrain_view.to_local(active_goat.muzzle_origin())
	var body_center := terrain_view.to_local(active_goat.to_global(Rect2(goat_body).get_center()))
	var base_pixel := Vector2i(muzzle_base.floor())
	if terrain.is_solid(base_pixel.x, base_pixel.y):
		muzzle_base = body_center
	var item_bounds: Array[Rect2] = []
	for item in solid_items:
		if not item.is_queued_for_deletion():
			var bounds := item.collision_bounds_in(terrain_view)
			item_bounds.append(bounds)
			if bounds.has_point(muzzle_base):
				muzzle_base = body_center
	var muzzle_motion := muzzle_tip - muzzle_base
	var terrain_hit := _terrain_hit_fraction(muzzle_base, muzzle_motion)
	var hit_fraction := terrain_hit if terrain_hit >= 0.0 else INF
	for bounds in item_bounds:
		hit_fraction = minf(hit_fraction, _segment_box_entry(muzzle_base, muzzle_motion, bounds))
	var origin := muzzle_tip
	if hit_fraction < INF:
		# Start just before the first obstruction so a close wall or item can catch the shot.
		origin = muzzle_base.move_toward(muzzle_tip, maxf(0.0, muzzle_motion.length() * hit_fraction - 0.01))
	_add_dirt_drop(dirt, origin, direction * Projectile.DEFAULT_SPEED * power)
	_spawn_trail_smoke(to_local(active_goat.dirt_smoke_position()), 1, 0.0)
	_consume_weapon_ammo(Goat.Mode.DIRT)
	_begin_retreat()


func _segment_box_entry(origin: Vector2, motion: Vector2, bounds: Rect2) -> float:
	# Intersect the time intervals in which the point is inside each axis of the box.
	var entry := 0.0
	var exit := INF
	for axis in 2:
		if motion[axis] == 0.0:
			if origin[axis] < bounds.position[axis] or origin[axis] >= bounds.end[axis]:
				return INF
			continue
		var first := (bounds.position[axis] - origin[axis]) / motion[axis]
		var second := (bounds.end[axis] - origin[axis]) / motion[axis]
		entry = maxf(entry, minf(first, second))
		exit = minf(exit, maxf(first, second))
	return entry if entry < exit and entry <= 1.0 else INF


func _fire_mine_burst() -> void:
	var shooter := active_goat
	var shooter_ref: WeakRef = weakref(shooter)
	mine_burst = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	mine_burst.tween_interval(MINE_SHOT_INTERVAL)
	mine_burst.tween_callback(func() -> void:
		var remaining_shooter := shooter_ref.get_ref() as Goat
		if remaining_shooter != null:
			_launch_mine(remaining_shooter, SECOND_MINE_RANGE_MULTIPLIER)
	)
	mine_burst.finished.connect(func() -> void: mine_burst = null)
	_launch_mine(shooter, 1.0)
	_consume_weapon_ammo(Goat.Mode.MINES)
	_begin_retreat()


func _launch_mine(shooter: Goat, range_multiplier: float) -> void:
	if shooter.health <= 0:
		return
	var mine := PROXIMITY_MINE.instantiate() as ProximityMine
	mine.terrain_view = terrain_view
	mine.get_blast_radius = _blast_radius_pixels
	mine.solid_items = solid_items
	mine.exploded.connect(_queue_item_blast)
	mine.position = $Items.to_local(shooter.mines_muzzle_tip_position())
	mine.launch(Vector2(
		MINE_LAUNCH_VELOCITY.x * shooter.facing_direction * range_multiplier,
		MINE_LAUNCH_VELOCITY.y
	))
	$Items.add_child(mine)


func _fire_rocket_burst() -> void:
	var origins := active_goat.rocket_muzzle_positions()
	var direction := active_goat.aim_direction()
	var shooter := active_goat.get_hurtbox()
	rocket_burst_shooter = active_goat
	rocket_burst = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	for index in range(1, origins.size()):
		rocket_burst.tween_interval(ROCKET_INTERVAL)
		rocket_burst.tween_callback(_launch_rocket.bind(origins[index], direction, shooter))
	rocket_burst.finished.connect(_finish_rocket_burst)
	_launch_rocket(origins[0], direction, shooter)
	_consume_weapon_ammo(Goat.Mode.ROCKETS)
	_begin_retreat()


func _interrupt_rocket_burst(target: Goat) -> void:
	if target != rocket_burst_shooter:
		return
	rocket_burst.kill()
	_finish_rocket_burst()


func _finish_rocket_burst() -> void:
	rocket_burst = null
	rocket_burst_shooter = null


func _launch_rocket(origin: Vector2, direction: Vector2, shooter: GoatHurtbox) -> void:
	var rocket := ROCKET.instantiate() as Missile
	rocket.position = to_local(origin)
	var spread := deg_to_rad(randf_range(ROCKET_MIN_SPREAD_DEGREES, ROCKET_MAX_SPREAD_DEGREES))
	if randi_range(0, 1) == 0:
		spread = -spread
	rocket.velocity = direction.rotated(spread) * rocket.speed * fire_max_amount * ROCKET_SPEED_MULTIPLIER
	rocket.shooter_hurtbox = shooter
	rocket.terrain = terrain
	rocket.flight_bounds = projectile_bounds
	rocket.terrain_pixel_size = terrain_view.scale
	rocket.exploded_at.connect(_apply_projectile_blast.bind(
		rocket.blast_damage, ROCKET_BLAST_RADIUS, ROCKET_EXPLOSION_SCALE))
	rocket.trail_sampled.connect(_spawn_trail_smoke.bind(1))
	rocket.tree_exited.connect(func(): outstanding_rockets -= 1)
	outstanding_rockets += 1
	add_child(rocket)


func _fire_airstrike(target_x: float) -> void:
	var facing_sign := float(active_goat.facing_direction)
	var burst := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	outstanding_airstrike_drops += AIRSTRIKE_OFFSETS.size()
	for index in AIRSTRIKE_OFFSETS.size():
		var offset: float = AIRSTRIKE_OFFSETS[index] * terrain_view.scale.x * facing_sign
		var spawn_x := target_x + offset
		if index == 0:
			_drop_airstrike(spawn_x, facing_sign)
		else:
			burst.tween_interval(AIRSTRIKE_DURATION / (AIRSTRIKE_OFFSETS.size() - 1))
			burst.tween_callback(_drop_airstrike.bind(spawn_x, facing_sign))
	_consume_weapon_ammo(Goat.Mode.AIRSTRIKE)
	_begin_retreat()


func _drop_airstrike(spawn_x: float, facing_sign: float) -> void:
	var shot := AIRSTRIKE.instantiate() as Missile
	shot.position = Vector2(spawn_x, arena_bounds.position.y)
	shot.velocity.x = AIRSTRIKE_DRIFT_SPEED * facing_sign
	shot.lifetime = sqrt(2.0 * arena_bounds.size.y / shot.gravity) + 1.0
	shot.terrain = terrain
	shot.flight_bounds = projectile_bounds
	shot.terrain_pixel_size = terrain_view.scale
	shot.exploded_at.connect(_apply_projectile_blast.bind(shot.blast_damage))
	shot.impacted.connect(_roll_wind)
	shot.tree_exited.connect(func(): outstanding_airstrike_drops -= 1)
	add_child(shot)


func _fire_cannon() -> void:
	active_projectile = _launch_cannon_shot(
		CANNON, active_goat.muzzle_tip_position(), active_goat.aim_direction(), active_goat.get_hurtbox()
	)
	if cannon_followup_pending:
		_begin_retreat()
		return
	if turn_phase == TurnPhase.MOVE:
		cannon_followup_pending = true
		active_goat.mode = Goat.Mode.GOAT_ONLY
	_consume_weapon_ammo(Goat.Mode.CANNON)


func _fire_turret_bullet(origin: Vector2, direction: Vector2, turret: Turret) -> void:
	if direction.is_zero_approx():
		return
	var shot := _launch_cannon_shot(TURRET_BULLET, origin, direction, turret.hurtbox, TURRET_BULLET_GOAT_DAMAGE)
	outstanding_turret_bullets += 1
	shot.tree_exited.connect(func() -> void: outstanding_turret_bullets -= 1)


func _launch_cannon_shot(
	scene: PackedScene, origin: Vector2, direction: Vector2, source: Area2D, goat_damage: int = CANNON_DAMAGE
) -> Cannon:
	var shot := scene.instantiate() as Cannon
	var spread := deg_to_rad(randf_range(-CANNON_SPREAD_DEGREES, CANNON_SPREAD_DEGREES))
	shot.position = to_local(origin)
	shot.velocity = direction.rotated(spread) * shot.speed
	shot.terrain_view = terrain_view
	shot.flight_bounds = projectile_bounds
	shot.scorch_color = TERRAIN_BURN_COLOR
	shot.hit_target.connect(_apply_cannon_hit.bind(goat_damage))
	shot.hit_terrain.connect(_apply_cannon_terrain_hit)
	shot.carved_terrain.connect(_check_crow_perch)
	add_child(shot)
	shot.impact_cast.add_exception(source)
	_spawn_trail_smoke(shot.position, 1, 0.0)
	return shot


func _apply_cannon_hit(at: Vector2, target: Area2D, direction: Vector2, goat_damage: int) -> void:
	var damage := goat_damage if target is GoatHurtbox else CANNON_DAMAGE
	target.apply_damage(damage, direction)
	_apply_mini_blast(at, target)
	_spawn_mini_blast_smoke(at)


func _apply_cannon_terrain_hit(at: Vector2) -> void:
	var center := Vector2i(terrain_view.to_local(at).round())
	_apply_mini_blast(terrain_view.to_global(Vector2(center)), null)
	terrain_view.blast(center, MINI_BLAST_RADIUS, MINI_BLAST_SCORCH_WIDTH, TERRAIN_BURN_COLOR)
	_check_crow_perch()
	_spawn_mini_blast_smoke(at)


func _apply_mini_blast(at: Vector2, direct_hit: Area2D) -> void:
	blast_hit_goats.clear()
	var radius := MINI_BLAST_RADIUS * terrain_view.scale.x
	_apply_area_damage(at, radius, TURRET_BULLET_GOAT_DAMAGE, direct_hit, false)


func _spawn_mini_blast_smoke(at: Vector2) -> void:
	var wind_drift := (float(wind_speed) / wind_max) * TRAIL_SMOKE_WIND_SPEED
	var velocity := Vector2(wind_drift, -TRAIL_SMOKE_RISE_SPEED)
	_spawn_smoke(to_local(at), SMOKE_FRAME_COUNT - 2, TRAIL_SMOKE_FRAME_SECONDS, velocity)


func _fire_laser() -> void:
	laser_elapsed = 0.0
	laser_hit_terrain = false
	laser_has_contact = false
	laser_contact_time = 0.0
	_aim_laser()
	_trace_laser()
	laser_line.show()
	laser_line.queue_redraw()
	_consume_weapon_ammo(Goat.Mode.LASER)
	_begin_retreat()


func _step_laser(delta: float) -> void:
	laser_elapsed += delta
	_trace_laser()
	if laser_has_contact:
		laser_contact_time += delta
		if laser_contact_time >= LASER_CONTACT_SECONDS or is_equal_approx(laser_contact_time, LASER_CONTACT_SECONDS):
			terrain_view.blast(laser_end_pixel, LASER_CARVE_RADIUS, 0, Color.TRANSPARENT)
			_check_crow_perch()
			laser_contact_time = 0.0
			_trace_laser()
	var duration := LASER_HIT_SECONDS if laser_hit_terrain else LASER_MISS_SECONDS
	if laser_elapsed >= duration or is_equal_approx(laser_elapsed, duration):
		laser_line.hide()


func _aim_laser() -> void:
	var muzzle := active_goat.muzzle_tip_position()
	laser_origin = terrain_view.to_local(muzzle)
	var direction := terrain_view.to_local(muzzle + active_goat.aim_direction()) - laser_origin
	laser_motion = direction.normalized() * LASER_RANGE


func _trace_laser() -> void:
	if _match_setup == null:
		_aim_laser()
	var fraction := _terrain_hit_fraction(laser_origin, laser_motion)
	var has_contact := fraction >= 0.0
	var start := Vector2i(laser_origin.floor())
	var end := Vector2i((laser_origin + laser_motion * (fraction if has_contact else 1.0)).floor())
	if has_contact != laser_has_contact or end != laser_end_pixel:
		laser_contact_time = 0.0
	laser_has_contact = has_contact
	laser_hit_terrain = laser_hit_terrain or has_contact
	if start != laser_start_pixel or end != laser_end_pixel:
		laser_start_pixel = start
		laser_end_pixel = end
		laser_line.queue_redraw()


func _check_crow_perch() -> void:
	if is_instance_valid(crow):
		crow.check_perch_after_blast(terrain)


func _setup_weapon_panel(states: Dictionary[Goat.Mode, WeaponStartingState]) -> void:
	for mode in WEAPON_METERS:
		var meter := weapons_panel.get_node(WEAPON_METERS[mode]) as AnimatedSprite2D
		var button := meter.get_parent() as TextureButton
		button.focus_mode = Control.FOCUS_NONE
		button.pressed.connect(_on_weapon_button_pressed.bind(mode))
		weapon_buttons[mode] = button
		weapon_button_labels[mode] = button.find_children("*", "Label", false)[0] as Label
		if mode != Goat.Mode.GOAT_ONLY:
			var state := states[mode]
			weapon_states[mode] = WeaponStartingState.new(WeaponStartingState.Kind.UNLIMITED) if unlimited_weapons \
					else WeaponStartingState.new(state.kind, state.ammo, state.turns_remaining)
			_update_weapon_meter(mode)


func _on_weapon_button_pressed(mode: Goat.Mode) -> void:
	_select_equipment(mode)
	# The button toggles itself even when the command leaves the selection unchanged.
	_update_weapon_selection()


func _pointer_over_weapon_button(point: Vector2) -> bool:
	for button: TextureButton in weapon_buttons.values():
		var local_point := button.get_global_transform_with_canvas().affine_inverse() * point
		if button.is_visible_in_tree() and Rect2(Vector2.ZERO, button.size).has_point(local_point):
			return true
	return false


func _is_weapon_available(mode: Goat.Mode) -> bool:
	if mode == Goat.Mode.GOAT_ONLY or (cannon_followup_pending and mode == Goat.Mode.CANNON):
		return true
	if cannon_followup_pending and mode != Goat.Mode.GRAPPLE:
		return false
	return weapon_states[mode].is_available()


func _update_weapon_selection() -> void:
	current_weapon_label.text = ""
	for mode in weapon_buttons:
		var button := weapon_buttons[mode]
		var label := weapon_button_labels[mode]
		var selected := active_goat != null and active_goat.mode == mode
		button.disabled = not _can_use_weapons() or not _is_weapon_available(mode)
		button.set_pressed_no_signal(selected and not button.disabled)
		if button.disabled:
			label.add_theme_color_override(&"font_color", DISABLED_WEAPON_LABEL_COLOR)
		elif selected:
			label.add_theme_color_override(&"font_color", SELECTED_WEAPON_LABEL_COLOR)
		else:
			label.remove_theme_color_override(&"font_color")
		if selected and mode != Goat.Mode.GOAT_ONLY:
			var weapon_name := button.name.trim_suffix("B")
			if mode == Goat.Mode.GRENADE:
				weapon_name += " - %ds" % grenade_fuse_seconds
			current_weapon_label.text = weapon_name


func _update_weapon_meter(mode: Goat.Mode) -> void:
	var meter := weapons_panel.get_node(WEAPON_METERS[mode]) as AnimatedSprite2D
	var state := weapon_states[mode]
	match state.kind:
		WeaponStartingState.Kind.UNLIMITED, WeaponStartingState.Kind.OFF:
			meter.animation = &"WeaponOn"
			meter.frame = int(state.kind == WeaponStartingState.Kind.OFF)
		WeaponStartingState.Kind.DELAYED:
			meter.animation = &"WeaponTime"
			meter.frame = state.turns_remaining
		WeaponStartingState.Kind.LIMITED, WeaponStartingState.Kind.DISABLED:
			meter.animation = &"WeaponAmmo"
			meter.frame = state.ammo if state.kind == WeaponStartingState.Kind.LIMITED else 0


func _consume_weapon_ammo(mode: Goat.Mode) -> void:
	var state := weapon_states[mode]
	if state.kind != WeaponStartingState.Kind.LIMITED:
		return
	state.ammo -= 1
	if state.ammo == 0:
		state.kind = WeaponStartingState.Kind.DISABLED
	_update_weapon_meter(mode)
	_update_weapon_selection()


func advance_weapon_turn() -> void:
	for mode in weapon_states:
		var state := weapon_states[mode]
		if state.kind != WeaponStartingState.Kind.DELAYED:
			continue
		state.turns_remaining -= 1
		if state.turns_remaining == 0:
			state.kind = WeaponStartingState.Kind.LIMITED
			state.ammo = 1
		_update_weapon_meter(mode)
	_update_weapon_selection()


func _update_weapon_label() -> void:
	var label_text := ""
	if is_instance_valid(active_goat) and _is_weapon_available(active_goat.mode):
		match active_goat.mode:
			Goat.Mode.AIRSTRIKE, Goat.Mode.MINES:
				if not selecting_target and _can_use_ground_controls() and _shot_simulation_finished():
					label_text = "v"
			Goat.Mode.TURRET:
				if active_goat.has_carried_turret():
					label_text = "v"
	weapon_label.visible = not label_text.is_empty()
	if weapon_label.visible:
		if weapon_label.text != label_text:
			weapon_label.text = label_text
			weapon_label.reset_size()
		weapon_label.position = (active_goat.weapon_label_screen_position()
				- weapon_label.size * 0.5
				- Vector2(0, weapon_label.get_line_height())).round()


func _shot_simulation_finished() -> bool:
	return (
		not is_instance_valid(active_projectile)
		and (not is_instance_valid(launched_turret) or not launched_turret.is_flying)
		and rocket_burst == null
		and mine_burst == null
		and not laser_line.visible
		and outstanding_rockets == 0
		and outstanding_airstrike_drops == 0
		and active_dirt_drops == 0
		and pending_item_blasts.is_empty()
		and get_tree().get_node_count_in_group(LevelItem.DETONATING_GROUP) == 0
	)


func _fire_projectile(direction: Vector2, power: float = 1.0) -> Projectile:
	if not _can_use_weapons() or not _shot_simulation_finished():
		return null
	var projectile := super(direction, power)
	if projectile == null:
		return null
	active_projectile = projectile
	if active_goat.mode == Goat.Mode.HOMING:
		var homing := projectile as Homing
		homing.target = target_marker.position
		homing.guided_speed = homing.speed * fire_max_amount
		homing.tree_exiting.connect(target_marker.queue_free)
		target_marker = null
	projectile.terrain = terrain
	projectile.flight_bounds = projectile_bounds
	projectile.terrain_pixel_size = terrain_view.scale
	projectile.exploded_at.connect(_apply_projectile_blast.bind(projectile.blast_damage))
	projectile.impacted.connect(_roll_wind)
	if projectile is Grenade:
		projectile.ground_response = _grenade_ground_response
		_spawn_trail_smoke(projectile.position, 1, 0.0)
	elif projectile is Missile:
		projectile.wind_acceleration = (float(wind_speed) / wind_max) * wind_scale
		projectile.trail_sampled.connect(_spawn_trail_smoke)
	_consume_weapon_ammo(active_goat.mode)
	_begin_retreat()
	return projectile


func _grenade_ground_response(impact_velocity: Vector2, footprint: Rect2i) -> Vector2:
	var rebound := _ground_rebound(impact_velocity, _footprint_ground_normal(footprint), Grenade.BOUNCE_RESTITUTION)
	return rebound if rebound.y < -bounce_stop_speed else Vector2.ZERO


func _apply_projectile_blast(
	world_pixel: Vector2i, direct_hit: Area2D, travel_direction: Vector2, peak_damage: int,
	radius_override := -1, visual_scale := 1.0
) -> void:
	var at := to_global(Vector2(world_pixel))
	var damage_center := terrain_view.to_global(terrain_view.to_local(at).floor())
	_apply_blast(at, damage_center, direct_hit, travel_direction, peak_damage, radius_override, visual_scale)


func _queue_item_blast(center: Vector2, damage: int, radius_override := -1, visual_scale := 1.0) -> void:
	pending_item_blasts.append(_apply_blast.bind(
		center, center, null, Vector2.ZERO, damage, radius_override, visual_scale
	))


func _blast_radius_pixels() -> int:
	return roundi(explosion_radius)


func _apply_blast(
	at: Vector2, damage_center: Vector2, direct_hit: Area2D, travel_direction: Vector2, peak_damage: int,
	radius_override := -1, visual_scale := 1.0
) -> void:
	_play_explosion(to_local(at), visual_scale)
	_shake_camera()
	var pixel := Vector2i(terrain_view.to_local(at).floor())
	var radius := _blast_radius_pixels() if radius_override < 0 else radius_override
	# Damage signals sample the surface synchronously, before the bitmap changes.
	blast_hit_goats.clear()
	if direct_hit:
		direct_hit.apply_damage(peak_damage, travel_direction)
	_apply_area_damage(damage_center, radius * terrain_view.scale.x, peak_damage, direct_hit)
	_spread_blast_knockback()
	var surface_normal := _estimate_impact_normal(pixel, travel_direction)
	var crater := terrain_view.blast(pixel, radius, roundi(scorch_radius_modifier), TERRAIN_BURN_COLOR)
	_check_crow_perch()
	_throw_blast_dirt(pixel, crater.erased_pixels, surface_normal)


func _apply_area_damage(
	center: Vector2, radius: float, peak_damage: int, direct_hit: Area2D, use_falloff := true
) -> void:
	if radius <= 0.0 or peak_damage <= 0:
		return
	var hurtbox_count := get_tree().get_node_count_in_group(&"goat_hurtboxes")
	hurtbox_count += get_tree().get_node_count_in_group(&"level_items")
	if hurtbox_count == 0:
		return
	var circle := CircleShape2D.new()
	circle.radius = radius
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = circle
	query.transform = Transform2D(0.0, center)
	query.collision_mask = GoatHurtbox.COLLISION_MASK | LevelItem.COLLISION_MASK
	query.collide_with_bodies = false
	query.collide_with_areas = true
	var hits := get_world_2d().direct_space_state.intersect_shape(query, hurtbox_count)
	for hit in hits:
		var hurtbox: Area2D = hit.collider
		if hurtbox == direct_hit or hurtbox.is_queued_for_deletion():
			continue
		var damage := peak_damage
		if use_falloff:
			var shape_node: CollisionShape2D = hurtbox.collider
			# Measure to the nearest point so even a grazing blast can damage the hitbox.
			var bounds := shape_node.shape.get_rect()
			var nearest := shape_node.to_local(center).clamp(bounds.position, bounds.end)
			var distance := center.distance_to(shape_node.to_global(nearest))
			var falloff := clampf((1.0 - distance / radius) / 0.9, 0.0, 1.0)
			damage = roundi(peak_damage * falloff)
			if hurtbox is TurretHurtbox and distance <= radius:
				damage = maxi(1, damage)
		if hurtbox is ProximityMine:
			hurtbox.apply_damage(damage, hurtbox.global_position - center)
		else:
			hurtbox.apply_damage(damage)


func _estimate_impact_normal(center: Vector2i, travel_direction: Vector2) -> Vector2:
	# Nearby solid pixels pull inward. Reverse that direction to point toward open air.
	var inward := Vector2.ZERO
	for y in range(-4, 5):
		for x in range(-4, 5):
			if terrain.is_solid(center.x + x, center.y + y):
				inward += Vector2(x, y)
	if inward.is_zero_approx():
		return Vector2.UP if travel_direction.is_zero_approx() else -travel_direction
	return (-inward / terrain_view.scale).normalized()


func _throw_blast_dirt(center: Vector2i, erased_pixels: int, surface_normal: Vector2) -> void:
	var budget := erased_pixels / 8.0
	var smallest: int = BLAST_DIRT_PIXELS.back()
	if budget < smallest * 0.5:
		return
	var largest: int = BLAST_DIRT_PIXELS.front()
	var max_chunks := clampi(floori(budget / smallest), 3, 5)
	var min_chunks := clampi(ceili(budget / largest), 3, max_chunks)
	var chunk_count := randi_range(min_chunks, max_chunks)

	# Keep one frame combination for each reachable pixel total.
	var combinations: Dictionary[int, PackedInt32Array] = {0: PackedInt32Array()}
	for chunk in chunk_count:
		var next: Dictionary[int, PackedInt32Array] = {}
		for total in combinations:
			for frame in BLAST_DIRT_PIXELS.size():
				var new_total: int = total + BLAST_DIRT_PIXELS[frame]
				if not next.has(new_total):
					var candidate_frames := combinations[total].duplicate()
					candidate_frames.append(frame)
					next[new_total] = candidate_frames
		combinations = next
	var best_total := 0
	for total in combinations:
		if absf(total - budget) < absf(best_total - budget) or best_total == 0:
			best_total = total

	var sheet := BLAST_DIRT_TEXTURE.get_image()
	var size := Vector2i.ONE * BLAST_DIRT_FRAME_SIZE
	var selected_frames := combinations[best_total]
	for frame in selected_frames:
		var region := Rect2i(Vector2i(frame * size.x, 0), size)
		var stamp := ImageTexture.create_from_image(sheet.get_region(region))
		var angle := randf_range(-PI * 0.42, PI * 0.42)
		var launch_velocity := surface_normal.rotated(angle) * randf_range(140.0, 220.0)
		_spawn_dirt(Vector2(center), stamp, launch_velocity)


func _play_explosion(hit_position: Vector2, visual_scale: float) -> void:
	var explosion := Sprite2D.new()
	explosion.texture = EXPLOSION_TEXTURE
	explosion.hframes = roundi(EXPLOSION_TEXTURE.get_width() / float(EXPLOSION_TEXTURE.get_height()))
	explosion.position = hit_position
	explosion.scale = terrain_view.scale * visual_scale
	explosion.z_index = 1
	add_child(explosion)

	var animation := explosion.create_tween()
	for frame in range(1, explosion.hframes):
		animation.tween_interval(EXPLOSION_FRAME_SECONDS)
		animation.tween_property(explosion, "frame", frame, 0.0)
	animation.tween_interval(EXPLOSION_FRAME_SECONDS)
	animation.tween_callback(explosion.queue_free)
	_spawn_explosion_smoke(hit_position)


func _spawn_explosion_smoke(center: Vector2) -> void:
	_spawn_smoke_burst(center, randi_range(6, 10), SMOKE_SPAWN_RADIUS)


func _on_goat_bounced(target: Goat) -> void:
	_interrupt_rocket_burst(target)
	var impact_position := target.position + Vector2(0, goat_body.end.y)
	_spawn_smoke_burst(impact_position, randi_range(1, 2), 0.0)


func _spawn_smoke_burst(center: Vector2, count: int, radius: float) -> void:
	for particle in range(count):
		var direction := Vector2.from_angle(randf() * TAU)
		var spawn_position := center + direction * (sqrt(randf()) * radius)
		var first_frame := randi_range(0, SMOKE_FRAME_COUNT - 1)
		var velocity := direction * randf_range(6.0, 120.0)
		_spawn_smoke(spawn_position, first_frame, SMOKE_FRAME_SECONDS, velocity)


func _spawn_trail_smoke(at: Vector2, skip_frames := 0, jitter := TRAIL_SMOKE_JITTER) -> void:
	var offset := Vector2(
		randf_range(-jitter, jitter),
		randf_range(-jitter, jitter)
	)
	var first_frame := randi_range(TRAIL_SMOKE_MIN_START_FRAME, TRAIL_SMOKE_MAX_START_FRAME) + skip_frames
	var wind_drift := (float(wind_speed) / wind_max) * TRAIL_SMOKE_WIND_SPEED
	var velocity := Vector2(wind_drift, -TRAIL_SMOKE_RISE_SPEED)
	_spawn_smoke(at + offset, first_frame, TRAIL_SMOKE_FRAME_SECONDS, velocity)


func _spawn_smoke(at: Vector2, first_frame: int, frame_seconds: float, velocity: Vector2) -> void:
	var smoke := Sprite2D.new()
	smoke.texture = SMOKE_TEXTURE
	smoke.hframes = SMOKE_FRAME_COUNT
	smoke.frame = first_frame
	smoke.position = at
	smoke.scale = terrain_view.scale
	smoke.z_index = 1
	add_child(smoke)

	var lifetime := (SMOKE_FRAME_COUNT - first_frame) * frame_seconds
	smoke.create_tween().tween_property(smoke, "position", at + velocity * lifetime, lifetime)

	var animation := smoke.create_tween()
	for frame in range(first_frame + 1, SMOKE_FRAME_COUNT):
		animation.tween_interval(frame_seconds)
		animation.tween_callback(smoke.set_frame.bind(frame))
	animation.tween_interval(frame_seconds)
	animation.tween_callback(smoke.queue_free)


func _roll_wind() -> void:
	if not wind_random:
		return
	var offset := randi_range(1, 2 * wind_max)
	_set_wind(wrapi(wind_speed + offset, -wind_max, wind_max + 1))


func _set_wind(speed: int) -> void:
	wind_speed = speed
	var strength := float(speed) / wind_max
	for layer in leaf_layers:
		layer.set_wind(strength)


func _apply_cloud_count() -> void:
	var layer_count := cloud_layers.size()
	var per_layer := floori(float(cloud_count) / layer_count)
	var remainder := cloud_count % layer_count
	for index in layer_count:
		cloud_layers[index].multimesh.visible_instance_count = per_layer + int(index < remainder)


func _apply_leaf_count() -> void:
	var layer_count := leaf_layers.size()
	var per_layer := floori(float(leaf_count) / layer_count)
	var remainder := leaf_count % layer_count
	for index in layer_count:
		leaf_layers[index].set_leaf_count(per_layer + int(index < remainder))
