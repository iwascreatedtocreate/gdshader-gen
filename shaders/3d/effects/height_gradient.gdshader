// height_gradient · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a MeshInstance3D: Surface Material Override (or Material Override) > New ShaderMaterial
// effects: height gradient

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

group_uniforms heightgrad;
uniform vec4 heightgrad_bottom : source_color = vec4(0.1, 0.3, 0.2, 1.0);
uniform vec4 heightgrad_top : source_color = vec4(0.75, 0.95, 0.45, 1.0);
uniform float heightgrad_min_y : hint_range(-10.0, 10.0, 0.05) = -1.0;
uniform float heightgrad_max_y : hint_range(-10.0, 10.0, 0.05) = 1.0;
uniform float heightgrad_amount : hint_range(0.0, 1.0, 0.01) = 1.0;
group_uniforms;

varying vec3 local_pos;

void vertex() {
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
		col.rgb = mix(col.rgb, g, heightgrad_amount);
	}
	ALBEDO = col.rgb;
	ROUGHNESS = rough;
	METALLIC = metal;
	SPECULAR = spec;
	EMISSION = emi;
}
