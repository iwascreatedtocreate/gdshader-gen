// gradient_map · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a MeshInstance3D: Surface Material Override (or Material Override) > New ShaderMaterial
// effects: gradient map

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

group_uniforms gradmap;
uniform vec4 gradmap_c1 : source_color = vec4(0.05, 0.07, 0.2, 1.0);
uniform vec4 gradmap_c2 : source_color = vec4(0.05, 0.6, 0.62, 1.0);
uniform vec4 gradmap_c3 : source_color = vec4(1.0, 0.92, 0.55, 1.0);
uniform float gradmap_amount : hint_range(0.0, 1.0, 0.01) = 1.0;
/** Scrolls the gradient, nice for lava and energy */
uniform float gradmap_cycle : hint_range(-2.0, 2.0, 0.01) = 0.0;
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
	// gradient map
	{
		float l = clamp(luma(col.rgb), 0.0, 1.0);
		l = gradmap_cycle != 0.0 ? fract(l + TIME * gradmap_cycle) : l;
		float seg = l * 2.0;
		vec3 g = gradmap_c1.rgb;
		g = mix(g, gradmap_c2.rgb, clamp(seg - 0.0, 0.0, 1.0));
		g = mix(g, gradmap_c3.rgb, clamp(seg - 1.0, 0.0, 1.0));
		col.rgb = mix(col.rgb, g, gradmap_amount);
	}
	ALBEDO = col.rgb;
	ROUGHNESS = rough;
	METALLIC = metal;
	SPECULAR = spec;
	EMISSION = emi;
}
