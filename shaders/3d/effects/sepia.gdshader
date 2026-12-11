// sepia · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a MeshInstance3D: Surface Material Override (or Material Override) > New ShaderMaterial
// effects: sepia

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

group_uniforms sepia;
uniform float sepia_amount : hint_range(0.0, 1.0, 0.01) = 1.0;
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
	// sepia
	{
		vec3 sp = vec3(dot(col.rgb, vec3(0.393, 0.769, 0.189)), dot(col.rgb, vec3(0.349, 0.686, 0.168)), dot(col.rgb, vec3(0.272, 0.534, 0.131)));
		col.rgb = mix(col.rgb, min(sp, vec3(1.0)), sepia_amount);
	}
	ALBEDO = col.rgb;
	ROUGHNESS = rough;
	METALLIC = metal;
	SPECULAR = spec;
	EMISSION = emi;
}
