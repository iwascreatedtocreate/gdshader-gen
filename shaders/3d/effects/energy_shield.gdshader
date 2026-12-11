// energy_shield · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a MeshInstance3D: Surface Material Override (or Material Override) > New ShaderMaterial
// effects: energy shield

shader_type spatial;
render_mode cull_disabled, unshaded;

group_uniforms surface;
uniform vec4 surface_albedo : source_color = vec4(0.82, 0.84, 0.88, 1.0);
uniform float surface_roughness : hint_range(0.0, 1.0, 0.01) = 0.55;
uniform float surface_metallic : hint_range(0.0, 1.0, 0.01) = 0.0;
uniform float surface_specular : hint_range(0.0, 1.0, 0.01) = 0.5;
uniform vec4 surface_emission : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform float surface_emission_energy : hint_range(0.0, 16.0, 0.05) = 1.0;
uniform bool surface_vertex_color = false;
group_uniforms;

// made for a SphereMesh around the player. drive shield_alpha from code to fade it on hits.
group_uniforms shield;
uniform vec4 shield_color : source_color = vec4(0.2, 0.7, 1.0, 1.0);
uniform float shield_alpha : hint_range(0.0, 1.0, 0.01) = 0.35;
uniform float shield_scale : hint_range(1.0, 40.0, 0.5) = 10.0;
uniform float shield_width : hint_range(0.01, 0.3, 0.005) = 0.06;
uniform float shield_pulse : hint_range(0.0, 6.0, 0.05) = 1.5;
uniform float shield_fresnel : hint_range(0.5, 8.0, 0.05) = 2.5;
uniform float shield_intensity : hint_range(0.0, 6.0, 0.05) = 1.6;
group_uniforms;

varying vec3 local_pos;

float hex_edge(vec2 p) {
	vec2 r = vec2(1.0, 1.7320508);
	vec2 h = r * 0.5;
	vec2 a = mod(p, r) - h;
	vec2 b = mod(p - h, r) - h;
	vec2 g = dot(a, a) < dot(b, b) ? a : b;
	g = abs(g);
	return 0.5 - max(dot(g, vec2(0.5, 0.8660254)), g.x);
}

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
	// energy shield
	{
		float f = pow(1.0 - clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0), shield_fresnel);
		float e = hex_edge(uv * vec2(2.0, 1.0) * shield_scale);
		float line = 1.0 - smoothstep(0.0, shield_width, e);
		float wave = 0.5 + 0.5 * sin(local_pos.y * 6.0 - TIME * shield_pulse * 3.0);
		float glow = line * (0.3 + 0.7 * wave);
		col.rgb = shield_color.rgb * 0.1;
		emi += shield_color.rgb * (glow + f) * shield_intensity;
		col.a = clamp(shield_alpha * (0.25 + glow) + f, 0.0, 1.0);
	}
	ALBEDO = col.rgb + emi;
	ALPHA = col.a;
}
