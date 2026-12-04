shader_type spatial;
render_mode cull_back, diffuse_lambert, specular_disabled;

uniform sampler2D albedo_tex : source_color, hint_default_white, filter_linear_mipmap;
uniform sampler2D orm_tex : hint_default_white, filter_linear_mipmap;
uniform bool has_orm = false;
uniform vec4 base_color : source_color = vec4(1.0);
uniform int material_kind = 0; // 0:matte/wall/roof, 1:foliage, 2:wood/leather, 3:metal, 4:glass/lantern
uniform vec3 shadow_tint : source_color = vec3(0.24, 0.26, 0.35);
uniform vec3 rim_color : source_color = vec3(1.0, 0.96, 0.90);
uniform float rim_strength = 0.10;
uniform float spec_strength = 0.0;
uniform vec3 hero = vec3(10000.0);
uniform bool occluding = false;

varying vec3 world_pos;
varying float v_ao;

float hash2(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float wash(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(hash2(i), hash2(i + vec2(1.0, 0.0)), f.x),
		mix(hash2(i + vec2(0.0, 1.0)), hash2(i + vec2(1.0, 1.0)), f.x),
		f.y
	);
}

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	if (occluding) {
		vec3 p = world_pos - (hero + vec3(0.0, 0.8, 0.0));
		vec3 ray = normalize(INV_VIEW_MATRIX[2].xyz);
		float depth = dot(p, ray);
		float radius = length(p - ray * depth);
		float fade = (1.0 - smoothstep(0.55, 1.45, radius)) * smoothstep(0.0, 1.35, depth);
		if (hash2(mod(floor(FRAGCOORD.xy), 5.0)) < fade * 0.80) {
			discard;
		}
	}
	vec3 tex = texture(albedo_tex, UV).rgb * base_color.rgb;
	vec2 grain = world_pos.xz + world_pos.y * vec2(0.28, 0.92);
	float pigment = wash(grain * 1.9) * 0.032 + wash(grain * vec2(9.0, 3.2)) * 0.022;
	float ao = has_orm ? clamp(texture(orm_tex, UV).r, 0.0, 1.0) : 1.0;
	v_ao = ao;
	AO = mix(0.72, 0.96, ao);
	ALBEDO = clamp(tex * (0.97 + pigment), vec3(0.0), vec3(1.0));
	ROUGHNESS = 0.88;
	METALLIC = 0.0;
	if (material_kind == 4) {
		EMISSION = ALBEDO * 0.22;
	}
}

void light() {
	vec3 N = normalize(NORMAL);
	vec3 L = normalize(LIGHT);
	vec3 V = normalize(VIEW);
	vec3 H = normalize(L + V);

	float ndl = dot(N, L);
	float ndh = max(dot(N, H), 0.0);
	float ndv = max(dot(N, V), 0.0);
	float att = clamp(ATTENUATION, 0.28, 1.0);
	float lit_val = ndl - (1.0 - v_ao) * 0.20;

	// Calibrated painterly 2-band cel ramp (matches character_paint.gdshader without linear blow-out!)
	float band = smoothstep(-0.08, 0.14, lit_val);
	float hi_band = smoothstep(0.48, 0.72, lit_val);
	vec3 lit_ramp = mix(shadow_tint, vec3(0.64), band) + vec3(0.14) * hi_band;
	lit_ramp *= att;

	vec3 spec_col = vec3(0.0);
	if (spec_strength > 0.01) {
		if (material_kind == 3) {
			float sharp = smoothstep(0.84, 0.91, ndh);
			float broad = smoothstep(0.55, 0.72, ndh) * 0.18;
			spec_col = mix(vec3(1.0), ALBEDO * 1.2 + vec3(0.15), 0.45) * (sharp + broad) * spec_strength * band;
		} else if (material_kind == 4) {
			spec_col = vec3(0.95, 1.0, 0.96) * smoothstep(0.88, 0.95, ndh) * spec_strength * max(band, 0.35);
		} else if (material_kind == 2) {
			spec_col = vec3(1.0, 0.93, 0.84) * smoothstep(0.82, 0.92, ndh) * spec_strength * band;
		}
	}
	float fresnel = pow(1.0 - ndv, 3.2);
	float rim = smoothstep(0.38, 0.68, fresnel) * smoothstep(-0.10, 0.45, ndl) * v_ao * rim_strength * att;

	DIFFUSE_LIGHT += (LIGHT_COLOR * lit_ramp / PI) + (LIGHT_COLOR * (spec_col + rim * rim_color) * 0.22);
}
