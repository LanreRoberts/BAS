class_name FighterStatic
extends Node3D
## Loads one supplied .glb as a STATIC fighter and places it correctly:
##   - auto-scales to a consistent target height
##   - grounds the feet to y = 0 (no floating / no clipping into sand)
##   - centers horizontally over its stand position
##   - rotates to face the opponent
##
## IMPORTANT (honesty): the supplied meshes contain NO skeleton and NO animation.
## This script therefore does NOT play character animation. The optional
## `idle_sway` below is a whole-mesh breathing bob at the node transform level —
## it is explicitly NOT skeletal/rig animation and is only a liveliness
## placeholder. Set idle_sway_enabled = false for a dead-still pose.

@export var glb_path: String = ""
@export var display_name: String = "FIGHTER"
@export var target_height: float = 1.85
@export var stand_position: Vector3 = Vector3.ZERO
@export var face_sign: float = 1.0          # +1 faces +X, -1 faces -X
@export var model_faces_back: bool = false  # flip if the mesh's front points -Z
@export var idle_sway_enabled: bool = true

var _model: Node3D
var _loaded: bool = false
var _sway_time: float = 0.0
var _base_y: float = 0.0


func _ready() -> void:
	position = stand_position
	_load_model()
	if _model != null:
		_orient()
		_base_y = position.y


func _load_model() -> void:
	# Primary path: editor-imported .glb -> PackedScene via load().
	var packed := load(glb_path)
	if packed is PackedScene:
		_model = (packed as PackedScene).instantiate()
	else:
		# Fallback: load the .glb at runtime (useful before/without editor import).
		_model = _runtime_gltf_load(glb_path)

	if _model == null:
		push_warning("FighterStatic: could not load '%s'. Add the .glb to assets/characters/." % glb_path)
		_add_placeholder()
		return

	add_child(_model)
	_fit_and_ground()
	_loaded = true


func _runtime_gltf_load(path: String) -> Node3D:
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	var abs_path := ProjectSettings.globalize_path(path)
	var err := doc.append_from_file(abs_path, state)
	if err != OK:
		return null
	var scene := doc.generate_scene(state)
	return scene as Node3D


func _fit_and_ground() -> void:
	# Compute the model's world-space AABB from all MeshInstance3D descendants.
	var aabb := _world_aabb(_model)
	if aabb.size.y <= 0.0001:
		return
	var s := target_height / aabb.size.y
	_model.scale = Vector3(s, s, s)

	# Recompute after scaling to place feet at y=0 and centre over origin.
	var scaled := _world_aabb(_model)
	var centre := scaled.position + scaled.size * 0.5
	_model.position.x -= centre.x
	_model.position.z -= centre.z
	_model.position.y -= scaled.position.y   # lift so the lowest point sits at 0


func _world_aabb(root: Node) -> AABB:
	var out := AABB()
	var first := true
	for mi in _all_mesh_instances(root):
		if mi.mesh == null:
			continue
		# Read the AABB from the mesh RESOURCE (renderer-independent, works headless)
		# rather than VisualInstance3D.get_aabb() which queries the render server.
		var local: AABB = mi.mesh.get_aabb()
		var t: Transform3D = mi.global_transform
		for i in range(8):
			var corner: Vector3 = local.position + Vector3(
				local.size.x * float(i & 1),
				local.size.y * float((i >> 1) & 1),
				local.size.z * float((i >> 2) & 1))
			var wp: Vector3 = t * corner
			if first:
				out = AABB(wp, Vector3.ZERO)
				first = false
			else:
				out = out.expand(wp)
	return out


func _all_mesh_instances(root: Node) -> Array[MeshInstance3D]:
	var result: Array[MeshInstance3D] = []
	if root is MeshInstance3D:
		result.append(root)
	for child in root.get_children():
		result.append_array(_all_mesh_instances(child))
	return result


func _orient() -> void:
	# Meshy exports typically face +Z. Rotate so the model's front faces the
	# opponent along X. face_sign +1 -> face +X (yaw -90deg); -1 -> face -X.
	var yaw := -PI * 0.5 * face_sign
	if model_faces_back:
		yaw += PI
	rotation.y = yaw


func _process(delta: float) -> void:
	if not _loaded or not idle_sway_enabled:
		return
	# Non-skeletal placeholder breathing: tiny vertical bob + micro yaw sway.
	_sway_time += delta
	position.y = _base_y + sin(_sway_time * 1.4) * 0.012
	rotation.y = (-PI * 0.5 * face_sign) + (PI if model_faces_back else 0.0) \
		+ sin(_sway_time * 0.7) * 0.01


func _add_placeholder() -> void:
	# Only used if the .glb is missing, so the scene still composes.
	var mi := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.height = target_height
	capsule.radius = 0.3
	mi.mesh = capsule
	mi.position.y = target_height * 0.5
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.7, 0.2, 0.2)
	mi.material_override = m
	add_child(mi)
	_model = mi
