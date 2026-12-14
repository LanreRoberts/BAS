class_name FightingCamera2p5D
extends Camera3D
## Cinematic 2.5D fighting camera.
## - Primarily side-on (looks along -Z at the fighters).
## - Frames both fighters, keeping both visible.
## - Auto-zooms: distance grows with fighter separation.
## - Smooth position tracking; a slight fixed tilt gives perspective depth.
## - No uncontrolled rotation (yaw/roll are fixed; only gentle look damping).

@export var fighter_a_path: NodePath
@export var fighter_b_path: NodePath

@export var base_distance: float = 6.0
@export var distance_per_separation: float = 1.15
@export var min_distance: float = 5.0
@export var max_distance: float = 12.0
@export var height_offset: float = 1.25
@export var look_height: float = 1.0
@export var tilt_degrees: float = 6.0        # subtle downward tilt for depth
@export var follow_lerp: float = 6.0

var _a: Node3D
var _b: Node3D
var _initialised: bool = false


func _ready() -> void:
	fov = 42.0
	near = 0.05
	far = 400.0
	_a = get_node_or_null(fighter_a_path)
	_b = get_node_or_null(fighter_b_path)
	# Snap to a good opening frame so there is no first-frame lurch.
	if _a != null and _b != null:
		_update(1.0, true)
		_initialised = true


func _process(delta: float) -> void:
	if _a == null or _b == null:
		return
	_update(delta, false)


func _update(delta: float, snap: bool) -> void:
	var pa := _a.global_position
	var pb := _b.global_position
	var midpoint := (pa + pb) * 0.5
	var separation: float = abs(pa.x - pb.x)

	var dist: float = clampf(
		base_distance + separation * distance_per_separation,
		min_distance, max_distance)

	# Side-on: camera sits on +Z, centred on the fighters' midpoint X.
	var desired := Vector3(midpoint.x, height_offset + midpoint.y, dist)

	if snap:
		global_position = desired
	else:
		var t: float = clampf(follow_lerp * delta, 0.0, 1.0)
		global_position = global_position.lerp(desired, t)

	# Look at the action with a fixed subtle tilt; yaw/roll stay locked.
	var look_target := Vector3(midpoint.x, look_height + midpoint.y, midpoint.z)
	look_at(look_target, Vector3.UP)
	rotate_object_local(Vector3.RIGHT, -deg_to_rad(tilt_degrees))
