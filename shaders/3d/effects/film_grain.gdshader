// film_grain · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a MeshInstance3D: Surface Material Override (or Material Override) > New ShaderMaterial
// effects: film grain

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

group_uniforms grain;
uniform float grain_amount : hint_range(0.0, 0.6, 0.005) = 0.1;
uniform float grain_size : hint_range(1.0, 8.0, 0.5) = 1.0;
/** 0 = static noise */
uniform float grain_fps : hint_range(0.0, 60.0, 1.0) = 24.0;
uniform bool grain_colored = false;
group_uniforms;

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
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
	// film grain
	{
		vec2 g = floor(FRAGCOORD.xy / grain_size);
		float tt = floor(TIME * grain_fps);
		vec3 n = grain_colored ? vec3(hash12(g + tt * 17.31), hash12(g + tt * 17.31 + 3.7), hash12(g + tt * 17.31 + 7.9)) : vec3(hash12(g + tt * 17.31));
		col.rgb += (n - 0.5) * grain_amount;
	}
	ALBEDO = col.rgb;
	ROUGHNESS = rough;
	METALLIC = metal;
	SPECULAR = spec;
	EMISSION = emi;
}
