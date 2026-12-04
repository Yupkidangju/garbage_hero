shader_type spatial;
render_mode diffuse_lambert, specular_disabled;

uniform vec4 base_color : source_color = vec4(1.0);
uniform sampler2D grain : source_color, hint_default_white, filter_linear_mipmap;
uniform sampler2D orm_tex : hint_default_white, filter_linear_mipmap;
uniform bool has_orm = false;
uniform int material_kind = 0; // 0:fabric, 1:face/skin, 2:hair, 3:leather, 4:metal, 5:glass
uniform vec3 shadow_tint : source_color = vec3(0.16, 0.17, 0.26);
uniform vec3 rim_color : source_color = vec3(0.95, 0.96, 1.0);
uniform float rim_strength = 0.22;
uniform float spec_strength = 0.16;
uniform float mat_roughness = 0.75;
uniform float mat_metallic = 0.0;

void fragment() {
	vec3 paint = COLOR.rgb;
	if (OUTPUT_IS_SRGB) {
		paint = mix(12.92 * paint, 1.055 * pow(max(paint, vec3(0.0)), vec3(1.0 / 2.4)) - 0.055, step(vec3(0.0031308), paint));
	}
	vec3 tex_col = texture(grain, UV).rgb;
	ALBEDO = paint * base_color.rgb * tex_col;
	// Keep anime face/skin 100% pure & free of muddy Cycles AO gray shadows!
	float ao = (has_orm && material_kind != 1) ? texture(orm_tex, UV).r : 1.0;
	AO = (material_kind == 1) ? 0.56 : mix(0.68, 0.94, ao);
	ROUGHNESS = mat_roughness;
	METALLIC = 0.0;
}

void light() {
	vec3 N = normalize(NORMAL);
	vec3 L = normalize(LIGHT);
	vec3 V = normalize(VIEW);
	vec3 H = normalize(L + V);

	float ao = (has_orm && material_kind != 1) ? texture(orm_tex, UV).r : 1.0;
	float ndl = dot(N, L);
	float ndh = max(dot(N, H), 0.0);
	float ndv = max(dot(N, V), 0.0);

	// Zero AO bias on anime face -> single razor-clean cel shadow edge just like 2D anime!
	float ao_bias = (material_kind == 1) ? 0.0 : 0.24;
	float lit_val = ndl - (1.0 - ao) * ao_bias;

	// Calibrated energy scale matching game's field & 2-light workshop preview without blow-out!
	float t0 = (material_kind == 1) ? -0.10 : -0.10;
	float t1 = (material_kind == 1) ? -0.02 : -0.01;
	float cel_main = smoothstep(t0, t1, lit_val);
	float cel_hi = smoothstep(0.48, 0.60, lit_val);

	// Clean pure 2-tone anime face shading (1 crisp shadow + 1 luminous peach lit tone, zero muddy mid-bands!)
	vec3 mid_val = (material_kind == 1) ? vec3(0.56, 0.52, 0.50) : vec3(0.62);
	vec3 hi_val = (material_kind == 1) ? vec3(0.06, 0.05, 0.05) : vec3(0.24);
	vec3 lit_ramp = mix(shadow_tint, mid_val, cel_main) + hi_val * cel_hi;
	lit_ramp *= clamp(ATTENUATION, 0.25, 1.0);

	// Material-specific cel highlights (hair angel-ring, satin leather, metallic gleam, glass glint)
	vec3 spec_col = vec3(0.0);
	if (material_kind == 2) {
		// Anime hair angel-ring cel highlight
		float band = smoothstep(0.76, 0.85, ndh) * (1.0 - smoothstep(0.93, 0.99, ndh) * 0.35);
		spec_col = vec3(0.76, 0.76, 0.98) * band * spec_strength * cel_main;
	} else if (material_kind == 3) {
		float sat = smoothstep(0.80, 0.88, ndh);
		spec_col = vec3(1.0, 0.92, 0.82) * sat * spec_strength * cel_main;
	} else if (material_kind == 4) {
		float sharp = smoothstep(0.82, 0.89, ndh);
		float broad = smoothstep(0.48, 0.65, ndh) * 0.22;
		spec_col = mix(vec3(1.0), ALBEDO * 1.25 + vec3(0.20), 0.45) * (sharp + broad) * spec_strength * cel_main;
	} else if (material_kind == 5) {
		float glint = smoothstep(0.88, 0.94, ndh);
		spec_col = vec3(0.90, 1.0, 0.98) * glint * spec_strength * max(cel_main, 0.35);
	}

	// Directional Fresnel rim light for crisp silhouette separation
	float fresnel = pow(1.0 - ndv, 3.2);
	float rim_mask = smoothstep(0.35, 0.62, fresnel) * smoothstep(-0.18, 0.42, ndl) * ao;
	vec3 rim = rim_color * rim_mask * rim_strength * clamp(ATTENUATION, 0.25, 1.0);

	DIFFUSE_LIGHT += (LIGHT_COLOR * lit_ramp / PI) + (LIGHT_COLOR * (spec_col + rim) * 0.26);
}
