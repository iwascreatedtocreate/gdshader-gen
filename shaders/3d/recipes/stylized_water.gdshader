// stylized_water · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a MeshInstance3D: Surface Material Override (or Material Override) > New ShaderMaterial
// effects: vertex wave, height gradient, rim glow (fresnel)

shader_type spatial;

group_uniforms surface;
uniform vec4 surface_albedo : source_color = vec4(0.1, 0.45, 0.65, 1.0);
uniform float surface_roughness : hint_range(0.0, 1.0, 0.01) = 0.1;
uniform float surface_metallic : hint_range(0.0, 1.0, 0.01) = 0.0;
uniform float surface_specular : hint_range(0.0, 1.0, 0.01) = 0.9;
uniform vec4 surface_emission : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform float surface_emission_energy : hint_range(0.0, 16.0, 0.05) = 1.0;
uniform bool surface_vertex_color = false;
group_uniforms;

// needs a mesh with enough vertices (PlaneMesh: raise subdivide width / depth).
group_uniforms wave3d;
uniform float wave3d_amplitude : hint_range(0.0, 1.0, 0.005) = 0.06;
uniform float wave3d_frequency : hint_range(0.0, 10.0, 0.05) = 1.2;
uniform float wave3d_speed : hint_range(-10.0, 10.0, 0.05) = 2.0;
group_uniforms;

group_uniforms heightgrad;
uniform vec4 heightgrad_bottom : source_color = vec4(0.05, 0.3, 0.5, 1.0);
uniform vec4 heightgrad_top : source_color = vec4(0.5, 0.9, 1.0, 1.0);
uniform float heightgrad_min_y : hint_range(-10.0, 10.0, 0.05) = -0.08;
uniform float heightgrad_max_y : hint_range(-10.0, 10.0, 0.05) = 0.08;
uniform float heightgrad_amount : hint_range(0.0, 1.0, 0.01) = 1.0;
group_uniforms;

group_uniforms fresnel;
uniform vec4 fresnel_color : source_color = vec4(0.7, 0.95, 1.0, 1.0);
uniform float fresnel_power : hint_range(0.25, 10.0, 0.05) = 4.0;
uniform float fresnel_intensity : hint_range(0.0, 10.0, 0.05) = 0.6;
uniform float fresnel_pulse : hint_range(0.0, 10.0, 0.1) = 0.0;
group_uniforms;

varying vec3 local_pos;

void vertex() {
	// vertex wave
	{
		float ph = length(VERTEX.xz) * wave3d_frequency * TAU + TIME * wave3d_speed;
		vec2 kdir = VERTEX.xz / max(length(VERTEX.xz), 0.0001);
		VERTEX.y += sin(ph) * wave3d_amplitude;
		vec2 g = kdir * cos(ph) * wave3d_amplitude * wave3d_frequency * TAU;
		NORMAL = normalize(NORMAL - vec3(g.x, 0.0, g.y) * NORMAL.y);
	}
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
