// tint · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a MeshInstance3D: Surface Material Override (or Material Override) > New ShaderMaterial
// effects: tint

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

group_uniforms tint;
uniform vec4 tint_color : source_color = vec4(1.0, 0.55, 0.2, 1.0);
uniform float tint_amount : hint_range(0.0, 1.0, 0.01) = 0.5;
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
	// tint
	{
		col.rgb = mix(col.rgb, clamp(tint_color.rgb * (luma(col.rgb) / max(luma(tint_color.rgb), 0.001)), 0.0, 1.0), tint_amount * tint_color.a);
	}
	ALBEDO = col.rgb;
	ROUGHNESS = rough;
	METALLIC = metal;
	SPECULAR = spec;
	EMISSION = emi;
}
