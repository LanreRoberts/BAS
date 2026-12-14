class_name RiggedFighter
extends Node3D
## Loads a RIGGED .glb (skeleton + skin, e.g. a Mixamo auto-rig converted to
## glTF) and places it like FighterStatic: auto-scaled to a common height,
## feet grounded, centered, facing the opponent. If the file contains animation
## clips, it plays the chosen one (or the first) on a loop.
##
## Honesty: this plays ONLY animations that actually exist in the file. A rig
## exported in bind/T-pose with no real clip will simply hold that pose — no
## motion is faked.

@export var glb_path: String = ""
@export var display_name: String = "FIGHTER"
@export var target_height: float = 1.85
@export var stand_position: Vector3 = Vector3.ZERO
@export var face_sign: float = 1.0
@export var model_faces_back: bool = false
@export var preferred_clip: String = "idle"   # substring match; falls back to first

var _model: Node3D
var _anim: AnimationPlayer


func _ready() -> void:
	position = stand_position
	_load()
	if _model != null:
		rotation.y = (-PI * 0.5 * face_sign) + (PI if model_faces_back else 0.0)
		_start_animation()


func _load() -> void:
	var packed := load(glb_path)
	if packed is PackedScene:
		_model = (packed as PackedScene).instantiate()
	else:
		var doc := GLTFDocument.new()
		var state := GLTFState.new()
		var err := doc.append_from_file(ProjectSettings.globalize_path(glb_path), state)
		if err == OK:
			_model = doc.generate_scene(state) as Node3D
	if _model == null:
		push_warning("RiggedFighter: could not load '%s'." % glb_path)
		return
	add_child(_model)
	_fit_and_ground()
	_anim = _find_anim_player(_model)


func _start_animation() -> void:
	if _anim == null:
		return
	var clips := _anim.get_animation_list()
	if clips.is_empty():
		return
	var chosen := String(clips[0])
	for c in clips:
		if String(c).to_lower().contains(preferred_clip.to_lower()):
			chosen = String(c)
			break
	# loop whichever clip we play
	var res := _anim.get_animation(chosen)
	if res != null:
		res.loop_mode = Animation.LOOP_LINEAR
	_anim.play(chosen)


func _find_anim_player(root: Node) -> AnimationPlayer:
	if root is AnimationPlayer:
		return root
	for child in root.get_children():
		var found := _find_anim_player(child)
		if found != null:
			return found
	return null


func _fit_and_ground() -> void:
	var aabb := _world_aabb(_model)
	if aabb.size.y <= 0.0001:
		return
	var s := target_height / aabb.size.y
	_model.scale = Vector3(s, s, s)
	var scaled := _world_aabb(_model)
	var centre := scaled.position + scaled.size * 0.5
	_model.position.x -= centre.x
	_model.position.z -= centre.z
	_model.position.y -= scaled.position.y


func _world_aabb(root: Node) -> AABB:
	var out := AABB()
	var first := true
	for mi in _all_mesh_instances(root):
		if mi.mesh == null:
			continue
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
