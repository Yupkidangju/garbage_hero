shader_type spatial;
render_mode cull_front, unshaded, shadows_disabled;

uniform float outline_scale = 0.82;
uniform vec3 ink_color : source_color = vec3(0.11, 0.12, 0.20);

void vertex() {
	// Per-vertex outline thickness mask stored in COLOR.a (0 on eyes/face detail, 1 on silhouette).
	float weight = clamp(COLOR.a, 0.0, 1.0);
	vec4 view_pos = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	vec4 clip = PROJECTION_MATRIX * view_pos;
	vec3 n_view = normalize(MODELVIEW_NORMAL_MATRIX * NORMAL);
	vec2 pixel_step = 2.0 / VIEWPORT_SIZE;
	vec2 screen_normal = n_view.xy / max(0.2, length(n_view.xy));
	vec4 physical_limit = PROJECTION_MATRIX * vec4(n_view.xy * (0.025 * weight), 0.0, 0.0);
	vec2 desired = screen_normal * pixel_step * (outline_scale * weight) * clip.w;
	clip.xy += sign(desired) * min(abs(desired), abs(physical_limit.xy));
	POSITION = clip;
}

void fragment() {
	ALBEDO = ink_color;
}
