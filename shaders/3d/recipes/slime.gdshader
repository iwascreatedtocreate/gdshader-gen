// slime · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a MeshInstance3D: Surface Material Override (or Material Override) > New ShaderMaterial
// effects: noise wobble, rim glow (fresnel)

shader_type spatial;

group_uniforms surface;
uniform vec4 surface_albedo : source_color = vec4(0.35, 0.85, 0.4, 1.0);
uniform float surface_roughness : hint_range(0.0, 1.0, 0.01) = 0.15;
uniform float surface_metallic : hint_range(0.0, 1.0, 0.01) = 0.0;
uniform float surface_specular : hint_range(0.0, 1.0, 0.01) = 0.8;
uniform vec4 surface_emission : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform float surface_emission_energy : hint_range(0.0, 16.0, 0.05) = 1.0;
uniform bool surface_vertex_color = false;
group_uniforms;

group_uniforms jelly;
uniform float jelly_amount : hint_range(0.0, 0.5, 0.005) = 0.07;
uniform float jelly_scale : hint_range(0.1, 10.0, 0.05) = 2.0;
uniform float jelly_speed : hint_range(0.0, 4.0, 0.01) = 1.1;
group_uniforms;

group_uniforms fresnel;
uniform vec4 fresnel_color : source_color = vec4(0.7, 1.0, 0.6, 1.0);
uniform float fresnel_power : hint_range(0.25, 10.0, 0.05) = 2.5;
uniform float fresnel_intensity : hint_range(0.0, 10.0, 0.05) = 0.8;
uniform float fresnel_pulse : hint_range(0.0, 10.0, 0.1) = 0.0;
group_uniforms;

float hash13(vec3 p3) {
	p3 = fract(p3 * 0.1031);
	p3 += dot(p3, p3.zyx + 31.32);
	return fract((p3.x + p3.y) * p3.z);
}

float value_noise3(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	vec3 u = f * f * (3.0 - 2.0 * f);
	float n000 = hash13(i);
	float n100 = hash13(i + vec3(1.0, 0.0, 0.0));
	float n010 = hash13(i + vec3(0.0, 1.0, 0.0));
	float n110 = hash13(i + vec3(1.0, 1.0, 0.0));
	float n001 = hash13(i + vec3(0.0, 0.0, 1.0));
	float n101 = hash13(i + vec3(1.0, 0.0, 1.0));
	float n011 = hash13(i + vec3(0.0, 1.0, 1.0));
	float n111 = hash13(i + vec3(1.0, 1.0, 1.0));
	float x0 = mix(mix(n000, n100, u.x), mix(n010, n110, u.x), u.y);
	float x1 = mix(mix(n001, n101, u.x), mix(n011, n111, u.x), u.y);
	return mix(x0, x1, u.z);
}

void vertex() {
	// noise wobble
	{
		float n = value_noise3(VERTEX * jelly_scale + vec3(0.0, TIME * jelly_speed, 0.0)) - 0.5;
		VERTEX += NORMAL * n * 2.0 * jelly_amount;
	}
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
