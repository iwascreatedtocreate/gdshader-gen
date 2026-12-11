// foliage_wind · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a MeshInstance3D: Surface Material Override (or Material Override) > New ShaderMaterial
// effects: foliage wind

shader_type spatial;

group_uniforms surface;
uniform vec4 surface_albedo : source_color = vec4(0.82, 0.84, 0.88, 1.0);
uniform float surface_roughness : hint_range(0.0, 1.0, 0.01) = 0.55;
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
uniform float wind3d_height : hint_range(0.1, 6.0, 0.05) = 1.2;
uniform vec2 wind3d_direction = vec2(1.0, 0.3);
uniform float wind3d_flutter : hint_range(0.0, 0.1, 0.001) = 0.01;
group_uniforms;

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
	ALBEDO = col.rgb;
	ROUGHNESS = rough;
	METALLIC = metal;
	SPECULAR = spec;
	EMISSION = emi;
}
