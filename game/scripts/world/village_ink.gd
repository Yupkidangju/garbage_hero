extends RefCounted
## Applies stylized cel + ORM + optional hero-occlusion shader to village Blender GLB props & buildings.

const PROP_SHADER = preload("res://scripts/world/village_prop.gdshader")
const PROP_SOLID_SHADER = preload("res://scripts/world/village_prop_solid.gdshader")
static var _cache: Dictionary = {}

static func _classify(source: StandardMaterial3D) -> Dictionary:
	var n := source.resource_name.to_lower()
	var has_orm_tex := source.roughness_texture != null or source.metallic_texture != null
	if "hair" in n or "leaf" in n or "foliage" in n:
		return {
			"kind": 1,
			"shadow_tint": Color(0.24, 0.30, 0.28),
			"rim_color": Color(0.96, 1.0, 0.84),
			"rim_strength": 0.14,
			"spec_strength": 0.04,
		}
	if "leather" in n or "wood" in n:
		return {
			"kind": 2,
			"shadow_tint": Color(0.24, 0.19, 0.20),
			"rim_color": Color(1.0, 0.94, 0.84),
			"rim_strength": 0.10,
			"spec_strength": 0.14,
		}
	if "glass" in n or (not has_orm_tex and source.roughness <= 0.18):
		return {
			"kind": 4,
			"shadow_tint": Color(0.26, 0.36, 0.40),
			"rim_color": Color(1.0, 0.97, 0.85),
			"rim_strength": 0.24,
			"spec_strength": 0.65,
		}
	if "metal" in n or (not has_orm_tex and source.metallic >= 0.45):
		return {
			"kind": 3,
			"shadow_tint": Color(0.20, 0.23, 0.30),
			"rim_color": Color(1.0, 0.96, 0.86),
			"rim_strength": 0.22,
			"spec_strength": 0.55,
		}
	return {
		"kind": 0,
		"shadow_tint": Color(0.24, 0.26, 0.35),
		"rim_color": Color(1.0, 0.96, 0.90),
		"rim_strength": 0.08,
		"spec_strength": 0.0,
	}

static func apply(model: Node3D, occluding: bool, fade_list: Array[ShaderMaterial]) -> void:
	for item in model.find_children("*", "MeshInstance3D", true, false):
		var mi := item as MeshInstance3D
		if mi.mesh == null:
			continue
		for i in mi.mesh.get_surface_count():
			var src := mi.mesh.surface_get_material(i) as StandardMaterial3D
			if src == null:
				continue
			var key := "%d_%d" % [src.get_instance_id(), int(occluding)]
			if not _cache.has(key):
				var cfg := _classify(src)
				var mat := ShaderMaterial.new()
				mat.shader = PROP_SHADER if occluding else PROP_SOLID_SHADER
				mat.set_shader_parameter("base_color", src.albedo_color)
				mat.set_shader_parameter("material_kind", cfg.kind)
				mat.set_shader_parameter("shadow_tint", cfg.shadow_tint)
				mat.set_shader_parameter("rim_color", cfg.rim_color)
				mat.set_shader_parameter("rim_strength", cfg.rim_strength)
				mat.set_shader_parameter("spec_strength", cfg.spec_strength)
				if occluding:
					mat.set_shader_parameter("occluding", true)
				if src.albedo_texture != null:
					mat.set_shader_parameter("albedo_tex", src.albedo_texture)
				var orm := src.roughness_texture if src.roughness_texture != null else src.metallic_texture
				if orm != null:
					mat.set_shader_parameter("orm_tex", orm)
					mat.set_shader_parameter("has_orm", true)
				_cache[key] = mat
			var chosen: ShaderMaterial = _cache[key]
			mi.set_surface_override_material(i, chosen)
			if occluding and not fade_list.has(chosen):
				fade_list.append(chosen)


static var _mesh_cache: Dictionary = {}

static func get_instanced_mesh(glb_path: String, occluding: bool, fade_list: Array[ShaderMaterial], tint_color := Color.WHITE) -> Mesh:
	if not ResourceLoader.exists(glb_path):
		return null
	var key := "%s_%d_%s" % [glb_path, int(occluding), tint_color.to_html(false)]
	if _mesh_cache.has(key):
		var cached: Mesh = _mesh_cache[key]
		if occluding:
			for i in cached.get_surface_count():
				var sm := cached.surface_get_material(i) as ShaderMaterial
				if sm != null and not fade_list.has(sm):
					fade_list.append(sm)
		return cached
	var packed := load(glb_path) as PackedScene
	if packed == null:
		return null
	var inst := packed.instantiate() as Node3D
	if inst == null:
		return null
	var result: Mesh = null
	for item in inst.find_children("*", "MeshInstance3D", true, false):
		var mi := item as MeshInstance3D
		if mi.mesh == null:
			continue
		result = mi.mesh.duplicate() as Mesh
		for i in result.get_surface_count():
			var src := result.surface_get_material(i) as StandardMaterial3D
			if src == null:
				continue
			var cfg := _classify(src)
			var mat := ShaderMaterial.new()
			mat.shader = PROP_SHADER if occluding else PROP_SOLID_SHADER
			mat.set_shader_parameter("base_color", src.albedo_color * tint_color)
			mat.set_shader_parameter("material_kind", cfg.kind)
			mat.set_shader_parameter("shadow_tint", cfg.shadow_tint)
			mat.set_shader_parameter("rim_color", cfg.rim_color)
			mat.set_shader_parameter("rim_strength", cfg.rim_strength)
			mat.set_shader_parameter("spec_strength", cfg.spec_strength)
			if occluding:
				mat.set_shader_parameter("occluding", true)
			if src.albedo_texture != null:
				mat.set_shader_parameter("albedo_tex", src.albedo_texture)
			var orm := src.roughness_texture if src.roughness_texture != null else src.metallic_texture
			if orm != null:
				mat.set_shader_parameter("orm_tex", orm)
				mat.set_shader_parameter("has_orm", true)
			result.surface_set_material(i, mat)
			if occluding and not fade_list.has(mat):
				fade_list.append(mat)
		break
	inst.free()
	if result != null:
		_mesh_cache[key] = result
	return result
