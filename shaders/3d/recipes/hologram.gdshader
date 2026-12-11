// hologram · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a MeshInstance3D: Surface Material Override (or Material Override) > New ShaderMaterial
// effects: hologram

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

group_uniforms holo3d;
uniform vec4 holo3d_color : source_color = vec4(0.25, 0.85, 1.0, 1.0);
uniform float holo3d_alpha : hint_range(0.0, 1.0, 0.01) = 0.45;
uniform float holo3d_density : hint_range(5.0, 400.0, 1.0) = 60.0;
uniform float holo3d_speed : hint_range(-20.0, 20.0, 0.1) = 4.0;
uniform float holo3d_fresnel : hint_range(0.5, 8.0, 0.05) = 2.0;
uniform float holo3d_intensity : hint_range(0.0, 4.0, 0.05) = 1.2;
uniform float holo3d_flicker : hint_range(0.0, 1.0, 0.01) = 0.15;
uniform float holo3d_glitch : hint_range(0.0, 1.0, 0.01) = 0.4;
group_uniforms;

varying vec3 world_pos;

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

void vertex() {
	// hologram
	{
		float gt = floor(TIME * 15.0);
		VERTEX.x += (hash12(vec2(floor(VERTEX.y * 20.0), gt)) - 0.5) * holo3d_glitch * 0.12 * step(0.85, hash12(vec2(gt, 2.0)));
	}
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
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
	// hologram
	{
		float f = pow(1.0 - clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0), holo3d_fresnel);
		float lines = smoothstep(0.2, 0.8, 0.5 + 0.5 * sin(world_pos.y * holo3d_density - TIME * holo3d_speed));
		float fl = 1.0 - holo3d_flicker * hash12(vec2(floor(TIME * 20.0), 5.0));
		col.rgb = holo3d_color.rgb * 0.15;
		emi += holo3d_color.rgb * (f * 1.5 + lines * 0.5 + 0.1) * fl * holo3d_intensity;
		col.a = clamp((holo3d_alpha * (0.35 + 0.65 * lines) + f) * fl, 0.0, 1.0);
	}
	ALBEDO = col.rgb + emi;
	ALPHA = col.a;
}
