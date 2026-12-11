// foliage · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a MeshInstance3D: Surface Material Override (or Material Override) > New ShaderMaterial
// effects: foliage wind, height gradient, soft wrap lighting

shader_type spatial;
render_mode cull_disabled;

group_uniforms surface;
uniform vec4 surface_albedo : source_color = vec4(0.35, 0.65, 0.25, 1.0);
uniform float surface_roughness : hint_range(0.0, 1.0, 0.01) = 0.8;
uniform float surface_metallic : hint_range(0.0, 1.0, 0.01) = 0.0;
uniform float surface_specular : hint_range(0.0, 1.0, 0.01) = 0.5;
uniform vec4 surface_emission : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform float surface_emission_energy : hint_range(0.0, 16.0, 0.05) = 1.0;
uniform bool surface_vertex_color = false;
group_uniforms;

// the mesh origin should be at its base. height is where the sway reaches full strength.
group_uniforms wind3d;
uniform float wind3d_strength : hint_range(0.0, 0.6, 0.005) = 0.1;
uniform float wind3d_speed : hint_range(0.0, 8.0, 0.05) = 1.5;
uniform float wind3d_height : hint_range(0.1, 6.0, 0.05) = 1.0;
uniform vec2 wind3d_direction = vec2(1.0, 0.3);
uniform float wind3d_flutter : hint_range(0.0, 0.1, 0.001) = 0.01;
group_uniforms;

group_uniforms heightgrad;
uniform vec4 heightgrad_bottom : source_color = vec4(0.12, 0.3, 0.1, 1.0);
uniform vec4 heightgrad_top : source_color = vec4(0.6, 0.9, 0.35, 1.0);
uniform float heightgrad_min_y : hint_range(-10.0, 10.0, 0.05) = -1.0;
uniform float heightgrad_max_y : hint_range(-10.0, 10.0, 0.05) = 1.0;
uniform float heightgrad_amount : hint_range(0.0, 1.0, 0.01) = 1.0;
group_uniforms;

group_uniforms softlight;
uniform float softlight_wrap : hint_range(0.0, 1.0, 0.01) = 0.5;
uniform vec4 softlight_tint : source_color = vec4(0.55, 0.5, 0.65, 1.0);
group_uniforms;

varying vec3 local_pos;

void vertex() {
	// foliage wind
	{
		float h = clamp(VERTEX.y / wind3d_height, 0.0, 1.0);
		h *= h;
		vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
		float sway = sin(TIME * wind3d_speed + wp.x * 0.5 + wp.z * 0.3) * 0.7 + sin(TIME * wind3d_speed * 2.1 + wp.x) * 0.3;
		VERTEX.xz += normalize(wind3d_direction + vec2(0.0001, 0.0)) * sway * wind3d_strength * h;
		VERTEX += NORMAL * sin(TIME * 9.0 + wp.x * 4.0 + wp.y * 3.0) * wind3d_flutter * h;
	}
	local_pos = VERTEX;
}

void fragment() {
	vec2 uv = UV;
	vec4 col = surface_albedo;
	if (surface_vertex_color) {
		col *= COLOR;
	}
	vec3 emi = surface_emission.rgb * surface_emission_energy;
	float rough = surface_roughness;
	float metal = surface_metallic;
	float spec = surface_specular;
	// height gradient
	{
		float k = smoothstep(heightgrad_min_y, heightgrad_max_y, local_pos.y);
		vec3 g = mix(heightgrad_bottom.rgb, heightgrad_top.rgb, k);
		col.rgb = mix(col.rgb, col.rgb * g, heightgrad_amount);
	}
	ALBEDO = col.rgb;
	ROUGHNESS = rough;
	METALLIC = metal;
	SPECULAR = spec;
	EMISSION = emi;
}

void light() {
	float ndl = dot(NORMAL, LIGHT);
	float d = clamp((ndl + softlight_wrap) / (1.0 + softlight_wrap), 0.0, 1.0) * ATTENUATION;
	DIFFUSE_LIGHT += mix(softlight_tint.rgb * d, vec3(1.0), d) * d * LIGHT_COLOR / PI;
}
