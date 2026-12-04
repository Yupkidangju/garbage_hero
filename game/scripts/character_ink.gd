extends RefCounted

const PAINT = preload("res://assets/models/character_paint.gdshader")
const OUTLINE = preload("res://assets/models/character_outline.gdshader")
static var _palette: Dictionary = {}
static var _ink: ShaderMaterial


static func _classify(source: StandardMaterial3D) -> Dictionary:
	var n := source.resource_name.to_lower()
	var has_orm_tex := source.roughness_texture != null or source.metallic_texture != null
	if "face" in n or "skin" in n:
		return {
			"kind": 1,
			"shadow_tint": Color(0.28, 0.19, 0.17),
			"rim_color": Color(1.0, 0.90, 0.82),
			"rim_strength": 0.12,
			"spec_strength": 0.0,
		}
	if "hair" in n:
		return {
			"kind": 2,
			"shadow_tint": Color(0.14, 0.14, 0.25),
			"rim_color": Color(0.76, 0.80, 1.0),
			"rim_strength": 0.26,
			"spec_strength": 0.42,
		}
	if "leather" in n:
		return {
			"kind": 3,
			"shadow_tint": Color(0.18, 0.13, 0.16),
			"rim_color": Color(1.0, 0.90, 0.80),
			"rim_strength": 0.20,
			"spec_strength": 0.22,
		}
	if "glass" in n or (not has_orm_tex and source.roughness <= 0.18):
		return {
			"kind": 5,
			"shadow_tint": Color(0.12, 0.24, 0.30),
			"rim_color": Color(0.82, 1.0, 0.96),
			"rim_strength": 0.45,
			"spec_strength": 0.95,
		}
	if "metal" in n or (not has_orm_tex and source.metallic >= 0.45):
		return {
			"kind": 4,
			"shadow_tint": Color(0.14, 0.16, 0.24),
			"rim_color": Color(1.0, 0.96, 0.84),
			"rim_strength": 0.34,
			"spec_strength": 0.72,
		}
	return {
		"kind": 0,
		"shadow_tint": Color(0.16, 0.17, 0.26),
		"rim_color": Color(0.95, 0.96, 1.0),
		"rim_strength": 0.18,
		"spec_strength": 0.06,
	}


static func apply(model: Node3D) -> void:
	if _ink == null:
		_ink = ShaderMaterial.new()
		_ink.shader = OUTLINE
	for item in model.find_children("*", "MeshInstance3D", true, false):
		var mesh_instance := item as MeshInstance3D
		if mesh_instance.mesh == null:
			continue
		for i in mesh_instance.mesh.get_surface_count():
			var source := mesh_instance.mesh.surface_get_material(i) as StandardMaterial3D
			if source == null:
				continue
			if not _palette.has(source):
				var cfg := _classify(source)
				var material := ShaderMaterial.new()
				material.shader = PAINT
				material.set_shader_parameter("base_color", source.albedo_color)
				material.set_shader_parameter("material_kind", cfg.kind)
				material.set_shader_parameter("shadow_tint", cfg.shadow_tint)
				material.set_shader_parameter("rim_color", cfg.rim_color)
				material.set_shader_parameter("rim_strength", cfg.rim_strength)
				material.set_shader_parameter("spec_strength", cfg.spec_strength)
				material.set_shader_parameter("mat_roughness", source.roughness)
				material.set_shader_parameter("mat_metallic", source.metallic)
				if source.albedo_texture != null:
					material.set_shader_parameter("grain", source.albedo_texture)
				var orm := source.roughness_texture if source.roughness_texture != null else source.metallic_texture
				if orm != null:
					material.set_shader_parameter("orm_tex", orm)
					material.set_shader_parameter("has_orm", true)
				material.next_pass = _ink
				_palette[source] = material
			mesh_instance.set_surface_override_material(i, _palette[source])
