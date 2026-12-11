// uv_ripple · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a MeshInstance3D: Surface Material Override (or Material Override) > New ShaderMaterial
// effects: uv ripple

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

group_uniforms uvwave;
uniform float uvwave_amount : hint_range(0.0, 0.1, 0.001) = 0.015;
uniform float uvwave_frequency : hint_range(0.0, 20.0, 0.1) = 4.0;
uniform float uvwave_speed : hint_range(0.0, 10.0, 0.05) = 2.0;
group_uniforms;

void fragment() {
	vec2 uv = UV;
	// uv ripple
	{
		uv += vec2(sin(uv.y * uvwave_frequency * TAU + TIME * uvwave_speed), cos(uv.x * uvwave_frequency * TAU + TIME * uvwave_speed)) * uvwave_amount;
	}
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
