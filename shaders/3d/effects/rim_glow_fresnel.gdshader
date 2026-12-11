// rim_glow_fresnel · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a MeshInstance3D: Surface Material Override (or Material Override) > New ShaderMaterial
// effects: rim glow (fresnel)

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

group_uniforms fresnel;
uniform vec4 fresnel_color : source_color = vec4(0.3, 0.8, 1.0, 1.0);
uniform float fresnel_power : hint_range(0.25, 10.0, 0.05) = 3.0;
uniform float fresnel_intensity : hint_range(0.0, 10.0, 0.05) = 2.0;
uniform float fresnel_pulse : hint_range(0.0, 10.0, 0.1) = 0.0;
group_uniforms;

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
	// rim glow (fresnel)
	{
		float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), fresnel_power);
		float pulse = fresnel_pulse > 0.0 ? 0.7 + 0.3 * sin(TIME * fresnel_pulse) : 1.0;
		emi += fresnel_color.rgb * f * fresnel_intensity * pulse;
	}
	ALBEDO = col.rgb;
	ROUGHNESS = rough;
	METALLIC = metal;
	SPECULAR = spec;
	EMISSION = emi;
}
