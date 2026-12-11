// 1_bit_threshold · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a MeshInstance3D: Surface Material Override (or Material Override) > New ShaderMaterial
// effects: 1-bit threshold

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

group_uniforms threshold;
uniform float threshold_threshold : hint_range(0.0, 1.0, 0.01) = 0.5;
uniform float threshold_softness : hint_range(0.0, 0.5, 0.01) = 0.02;
uniform vec4 threshold_dark : source_color = vec4(0.07, 0.06, 0.1, 1.0);
uniform vec4 threshold_light : source_color = vec4(0.95, 0.93, 0.86, 1.0);
group_uniforms;

float luma(vec3 c) {
	return dot(c, vec3(0.299, 0.587, 0.114));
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
	// 1-bit threshold
	{
		float k = smoothstep(threshold_threshold - threshold_softness, threshold_threshold + threshold_softness + 0.0001, luma(col.rgb));
		col.rgb = mix(threshold_dark.rgb, threshold_light.rgb, k);
	}
	ALBEDO = col.rgb;
	ROUGHNESS = rough;
	METALLIC = metal;
	SPECULAR = spec;
	EMISSION = emi;
}
