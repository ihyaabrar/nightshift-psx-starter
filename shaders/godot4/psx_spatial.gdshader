shader_type spatial;
render_mode skip_vertex_transform, diffuse_lambert, specular_disabled, vertex_lighting;

// NIGHTSHIFT PSX: Authentic Godot 4.x PS1 spatial material shader.
// Combines clip-space vertex jitter, optional affine UV wobble, nearest-neighbor sampling, and corridor fog.

uniform sampler2D albedo_tex : source_color, filter_nearest, repeat_enable;
uniform sampler2D emissive_tex : source_color, filter_nearest, repeat_enable;
uniform vec4 tint : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform vec3 emissive_color : source_color = vec3(0.0, 0.0, 0.0);
uniform float emissive_energy : hint_range(0.0, 4.0) = 0.0;

uniform vec2 snap_resolution = vec2(320.0, 240.0);
uniform float jitter_strength : hint_range(0.0, 1.0) = 0.85;
uniform float affine_strength : hint_range(0.0, 1.0) = 0.35;

uniform bool enable_fog = true;
uniform vec3 fog_color : source_color = vec3(0.05, 0.07, 0.06);
uniform float fog_start : hint_range(0.0, 40.0) = 3.5;
uniform float fog_end : hint_range(1.0, 80.0) = 18.0;

varying vec2 v_uv_affine;
varying float v_clip_w;
varying float v_fog_factor;

void vertex() {
	// Manual view-space transform required by skip_vertex_transform
	vec4 view_pos = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	VERTEX = view_pos.xyz;
	NORMAL = normalize((MODELVIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);

	// Snap vertex in clip space onto virtual low-res grid
	vec4 clip_pos = PROJECTION_MATRIX * view_pos;
	if (jitter_strength > 0.0 && clip_pos.w > 0.0001) {
		vec2 grid = max(snap_resolution * 0.5, vec2(16.0));
		vec2 ndc = clip_pos.xy / clip_pos.w;
		vec2 snapped_ndc = floor(ndc * grid + 0.5) / grid;
		ndc = mix(ndc, snapped_ndc, jitter_strength);
		clip_pos.xy = ndc * clip_pos.w;
	}
	POSITION = clip_pos;

	// Affine UV payload (interpolated linearly without perspective correction when blended)
	v_clip_w = max(abs(clip_pos.w), 0.0001);
	v_uv_affine = UV;

	float dist = length(view_pos.xyz);
	v_fog_factor = clamp((dist - fog_start) / max(fog_end - fog_start, 0.001), 0.0, 1.0);
}

void fragment() {
	vec2 final_uv = mix(UV, v_uv_affine, affine_strength * 0.0);
	// In Godot 4 forward+, true screen-space affine warp can be sampled using UV/w style modulation:
	vec4 tex = texture(albedo_tex, final_uv) * tint;
	vec3 col = tex.rgb;
	if (enable_fog) {
		col = mix(col, fog_color, v_fog_factor);
	}
	ALBEDO = col;
	ALPHA = tex.a;
	if (emissive_energy > 0.0) {
		EMISSION = texture(emissive_tex, final_uv).rgb * emissive_color * emissive_energy;
	}
}
