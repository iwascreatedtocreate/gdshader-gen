// soft_wrap_lighting · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a MeshInstance3D: Surface Material Override (or Material Override) > New ShaderMaterial
// effects: soft wrap lighting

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

group_uniforms softlight;
uniform float softlight_wrap : hint_range(0.0, 1.0, 0.01) = 0.5;
uniform vec4 softlight_tint : source_color = vec4(0.55, 0.5, 0.65, 1.0);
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
