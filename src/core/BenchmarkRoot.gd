extends Node3D
## BenchmarkRoot — G-BAS-001 orchestrator.
## Builds the desert environment, spawns the two static fighters, creates the
## cinematic 2.5D camera and the mobile HUD, and wires restart/pause.
##
## Everything is constructed in code so the project runs by construction without
## a hand-authored node tree. Combat, AI, and animation are intentionally absent
## (out of scope for this build).

# Fighter A: the Battleworn Sentinel mesh matches the Justice Hale reference art
# (star-spangled scarf, eagle insignia) — identity confirmed by visual match.
const FIGHTER_A_GLB := "res://assets/characters/battleworn.glb"
const FIGHTER_A_NAME := "JUSTICE HALE"
# Fighter B: the Crimson Sentinel mesh does NOT match any supplied named-fighter
# reference. It is used here as an unassigned benchmark opponent, NOT as canon.
# RIGGED version (Mixamo auto-rig -> glTF): has a 28-bone skeleton. Plays an
# animation clip if the file contains one; otherwise holds its rigged pose.
const FIGHTER_B_GLB := "res://assets/characters/crimson_rigged.glb"
const FIGHTER_B_NAME := "CRIMSON SENTINEL"
const FIGHTER_B_RIGGED := true

# Fighters stand apart on the X axis; the camera looks along -Z (side view).
const FIGHTER_SEPARATION := 2.4
const TARGET_HEIGHT := 1.85  # metres, for consistent scale across both meshes

var _camera: FightingCamera2p5D
var _hud: BenchmarkHUD
var _fighter_a: FighterStatic
var _fighter_b: Node3D


func _ready() -> void:
	# Landscape lock on handheld targets (project.godot also requests it).
	if OS.has_feature("mobile") or OS.has_feature("web"):
		DisplayServer.screen_set_orientation(DisplayServer.SCREEN_LANDSCAPE)

	_build_environment()
	_spawn_fighters()
	_build_camera()
	_build_hud()


func _build_environment() -> void:
	var env := DesertEnvironment.new()
	env.name = "DesertEnvironment"
	add_child(env)


func _spawn_fighters() -> void:
	_fighter_a = FighterStatic.new()
	_fighter_a.name = "Fighter_A"
	_fighter_a.glb_path = FIGHTER_A_GLB
	_fighter_a.display_name = FIGHTER_A_NAME
	_fighter_a.target_height = TARGET_HEIGHT
	_fighter_a.stand_position = Vector3(-FIGHTER_SEPARATION * 0.5, 0.0, 0.0)
	_fighter_a.face_sign = 1.0   # faces +X (toward opponent on the right)
	add_child(_fighter_a)

	if FIGHTER_B_RIGGED:
		var rb := RiggedFighter.new()
		rb.name = "Fighter_B"
		rb.glb_path = FIGHTER_B_GLB
		rb.display_name = FIGHTER_B_NAME
		rb.target_height = TARGET_HEIGHT
		rb.stand_position = Vector3(FIGHTER_SEPARATION * 0.5, 0.0, 0.0)
		rb.face_sign = -1.0
		add_child(rb)
		_fighter_b = rb
	else:
		var sb := FighterStatic.new()
		sb.name = "Fighter_B"
		sb.glb_path = FIGHTER_B_GLB
		sb.display_name = FIGHTER_B_NAME
		sb.target_height = TARGET_HEIGHT
		sb.stand_position = Vector3(FIGHTER_SEPARATION * 0.5, 0.0, 0.0)
		sb.face_sign = -1.0
		add_child(sb)
		_fighter_b = sb


func _build_camera() -> void:
	_camera = FightingCamera2p5D.new()
	_camera.name = "FightingCamera2p5D"
	_camera.fighter_a_path = _fighter_a.get_path()
	_camera.fighter_b_path = _fighter_b.get_path()
	add_child(_camera)
	_camera.current = true


func _build_hud() -> void:
	_hud = BenchmarkHUD.new()
	_hud.name = "BenchmarkHUD"
	_hud.fighter_a_name = FIGHTER_A_NAME
	_hud.fighter_b_name = FIGHTER_B_NAME
	add_child(_hud)
	_hud.restart_requested.connect(_on_restart)


func _on_restart() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()
