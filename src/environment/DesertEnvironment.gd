class_name DesertEnvironment
extends Node3D
## Procedural desert arena for G-BAS-001.
## Builds: noise-displaced sand terrain, scattered rock formations, distant
## fogged mountains, warm directional sunlight, sky + atmospheric fog, and a
## subtle wind-blown dust layer. No enclosed stadium — an open geography.
##
## Tuned conservatively for Android stability: modest terrain subdivision,
## CPUParticles for dust, one real-time shadow-casting light.

const TERRAIN_SIZE := 60.0
const TERRAIN_SUBDIV := 120          # 120x120 grid — gentle dunes, mobile-safe
const DUNE_HEIGHT := 1.4
const ARENA_FLAT_RADIUS := 4.5       # fighters stand on near-flat ground

var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.seed = 20261214
	_add_world_environment()
	_add_sun()
	_add_terrain()
	_add_rocks()
	_add_distant_mountains()
	_add_dust()


func _add_world_environment() -> void:
	var we := WorldEnvironment.new()
	var env := Environment.new()

	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.42, 0.56, 0.78)
	sky_mat.sky_horizon_color = Color(0.86, 0.80, 0.68)
	sky_mat.ground_horizon_color = Color(0.80, 0.70, 0.55)
	sky_mat.ground_bottom_color = Color(0.55, 0.45, 0.34)
	sky_mat.sun_angle_max = 30.0
	var sky := Sky.new()
	sky.sky_material = sky_mat

	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY

	env.ambient_light_energy = 0.7

	env.fog_enabled = true
	env.fog_light_color = Color(0.82, 0.74, 0.60)
	env.fog_density = 0.020           # thicker haze: distance reads as mountains, not glare
	env.fog_sky_affect = 0.5
	env.fog_aerial_perspective = 0.6

	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 0.9        # tamed so bright surfaces don't blow out on gl_compatibility
	env.ssao_enabled = false            # keep off for mobile stability
	env.glow_enabled = false

	we.environment = env
	add_child(we)


func _add_sun() -> void:
	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.light_color = Color(1.0, 0.94, 0.82)
	sun.light_energy = 1.05
	sun.shadow_enabled = true
	sun.shadow_bias = 0.04
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.directional_shadow_max_distance = 45.0
	sun.rotation_degrees = Vector3(-48.0, 35.0, 0.0)
	add_child(sun)


func _add_terrain() -> void:
	var noise := FastNoiseLite.new()
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	noise.frequency = 0.035
	noise.seed = 7

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var step := TERRAIN_SIZE / float(TERRAIN_SUBDIV)
	var half := TERRAIN_SIZE * 0.5

	# Build a grid of vertices, displaced by noise. Flatten a disc in the middle
	# so the fighters stand on level ground.
	var heights := {}
	for z in range(TERRAIN_SUBDIV + 1):
		for x in range(TERRAIN_SUBDIV + 1):
			var wx := -half + x * step
			var wz := -half + z * step
			var h := noise.get_noise_2d(wx, wz) * DUNE_HEIGHT
			var d := Vector2(wx, wz).length()
			if d < ARENA_FLAT_RADIUS:
				h = 0.0
			elif d < ARENA_FLAT_RADIUS + 3.0:
				var t := (d - ARENA_FLAT_RADIUS) / 3.0
				h *= t
			heights[Vector2i(x, z)] = h

	for z in range(TERRAIN_SUBDIV):
		for x in range(TERRAIN_SUBDIV):
			var x0 := -half + x * step
			var x1 := -half + (x + 1) * step
			var z0 := -half + z * step
			var z1 := -half + (z + 1) * step
			var h00: float = heights[Vector2i(x, z)]
			var h10: float = heights[Vector2i(x + 1, z)]
			var h01: float = heights[Vector2i(x, z + 1)]
			var h11: float = heights[Vector2i(x + 1, z + 1)]
			var v00 := Vector3(x0, h00, z0)
			var v10 := Vector3(x1, h10, z0)
			var v01 := Vector3(x0, h01, z1)
			var v11 := Vector3(x1, h11, z1)
			_add_tri(st, v00, v01, v11)
			_add_tri(st, v00, v11, v10)

	st.generate_normals()
	st.generate_tangents()
	var mesh := st.commit()

	var mi := MeshInstance3D.new()
	mi.name = "SandTerrain"
	mi.mesh = mesh
	mi.material_override = _sand_material()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	add_child(mi)


func _add_tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	# UVs scaled so the sand texture-noise tiles reasonably.
	st.set_uv(Vector2(a.x, a.z) * 0.25)
	st.add_vertex(a)
	st.set_uv(Vector2(b.x, b.z) * 0.25)
	st.add_vertex(b)
	st.set_uv(Vector2(c.x, c.z) * 0.25)
	st.add_vertex(c)


func _sand_material() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.78, 0.66, 0.47)
	m.roughness = 1.0
	m.metallic = 0.0
	# A faint noise texture breaks up the flat albedo without external files.
	var tex := NoiseTexture2D.new()
	var n := FastNoiseLite.new()
	n.noise_type = FastNoiseLite.TYPE_SIMPLEX
	n.frequency = 0.08
	tex.noise = n
	tex.width = 256
	tex.height = 256
	m.albedo_texture = tex
	m.uv1_scale = Vector3(6, 6, 6)
	m.albedo_texture_force_srgb = false
	return m


func _add_rocks() -> void:
	var rock_mat := StandardMaterial3D.new()
	rock_mat.albedo_color = Color(0.46, 0.40, 0.33)
	rock_mat.roughness = 0.95
	var count := 16
	for i in range(count):
		var ang := _rng.randf() * TAU
		var dist := _rng.randf_range(ARENA_FLAT_RADIUS + 2.0, 24.0)
		var pos := Vector3(cos(ang) * dist, 0.0, sin(ang) * dist)
		var rock := MeshInstance3D.new()
		# Low-poly boulder: a coarse sphere, flat-shaded, squashed and rotated
		# randomly — reads as weathered rock, not a primitive cube.
		var sm := SphereMesh.new()
		sm.radial_segments = _rng.randi_range(5, 7)
		sm.rings = _rng.randi_range(3, 4)
		var base := _rng.randf_range(0.5, 1.9)
		sm.radius = base
		sm.height = base * 2.0
		rock.mesh = sm
		rock.material_override = rock_mat
		# non-uniform squash + full random tumble so no two look alike
		rock.scale = Vector3(
			_rng.randf_range(0.9, 1.4),
			_rng.randf_range(0.45, 0.9),
			_rng.randf_range(0.9, 1.4))
		rock.rotation = Vector3(
			_rng.randf_range(-0.4, 0.4),
			_rng.randf() * TAU,
			_rng.randf_range(-0.4, 0.4))
		# seat it so it rests in the sand rather than floating
		rock.position = pos + Vector3(0, base * 0.35, 0)
		rock.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		add_child(rock)


func _add_distant_mountains() -> void:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.40, 0.36, 0.34)
	mat.roughness = 1.0
	for i in range(10):
		var ang := (float(i) / 10.0) * TAU + 0.2
		var dist := _rng.randf_range(80.0, 120.0)
		var mountain := MeshInstance3D.new()
		var pm := PrismMesh.new()
		var w := _rng.randf_range(30.0, 60.0)
		var hgt := _rng.randf_range(14.0, 34.0)
		pm.size = Vector3(w, hgt, w)
		mountain.mesh = pm
		mountain.material_override = mat
		mountain.position = Vector3(cos(ang) * dist, hgt * 0.5 - 2.0, sin(ang) * dist)
		mountain.rotation.y = _rng.randf() * TAU
		mountain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mountain)


func _add_dust() -> void:
	# Subtle wind-blown dust. CPUParticles3D for broad Android compatibility.
	var dust := CPUParticles3D.new()
	dust.name = "WindDust"
	dust.amount = 120
	dust.lifetime = 7.0
	dust.preprocess = 3.0
	dust.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	dust.emission_box_extents = Vector3(18, 3, 10)
	dust.direction = Vector3(1, 0.05, 0)
	dust.spread = 12.0
	dust.gravity = Vector3.ZERO
	dust.initial_velocity_min = 0.6
	dust.initial_velocity_max = 1.6
	dust.scale_amount_min = 0.02
	dust.scale_amount_max = 0.08
	var dmat := StandardMaterial3D.new()
	dmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	dmat.albedo_color = Color(0.88, 0.80, 0.63, 0.12)
	dmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dmat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	dust.material_override = dmat
	dust.position = Vector3(0, 2.0, 0)
	add_child(dust)
