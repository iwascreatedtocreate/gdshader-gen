// snowy_rock · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a MeshInstance3D: Surface Material Override (or Material Override) > New ShaderMaterial
// effects: noise wobble, top coverage

shader_type spatial;

group_uniforms surface;
uniform vec4 surface_albedo : source_color = vec4(0.42, 0.4, 0.38, 1.0);
uniform float surface_roughness : hint_range(0.0, 1.0, 0.01) = 0.9;
uniform float surface_metallic : hint_range(0.0, 1.0, 0.01) = 0.0;
uniform float surface_specular : hint_range(0.0, 1.0, 0.01) = 0.5;
uniform vec4 surface_emission : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform float surface_emission_energy : hint_range(0.0, 16.0, 0.05) = 1.0;
uniform bool surface_vertex_color = false;
group_uniforms;

group_uniforms jelly;
uniform float jelly_amount : hint_range(0.0, 0.5, 0.005) = 0.12;
uniform float jelly_scale : hint_range(0.1, 10.0, 0.05) = 1.6;
uniform float jelly_speed : hint_range(0.0, 4.0, 0.01) = 0.0;
group_uniforms;

group_uniforms snow;
uniform vec4 snow_color : source_color = vec4(0.95, 0.97, 1.0, 1.0);
uniform float snow_amount : hint_range(0.0, 1.0, 0.01) = 0.45;
uniform float snow_sharpness : hint_range(0.005, 0.5, 0.005) = 0.06;
uniform float snow_noise : hint_range(0.0, 1.0, 0.01) = 0.35;
uniform float snow_noise_scale : hint_range(0.2, 20.0, 0.1) = 4.0;
uniform float snow_roughness : hint_range(0.0, 1.0, 0.01) = 0.85;
group_uniforms;

varying vec3 world_pos;
varying vec3 world_normal;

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

float fbm3(vec3 p) {
	float v = 0.0;
	float a = 0.5;
	for (int i = 0; i < 4; i++) {
		v += a * value_noise3(p);
		p = p * 2.02 + vec3(13.1, 7.7, 3.3);
		a *= 0.5;
	}
	return v / 0.9375;
}

void vertex() {
	// noise wobble
	{
		float n = value_noise3(VERTEX * jelly_scale + vec3(0.0, TIME * jelly_speed, 0.0)) - 0.5;
		VERTEX += NORMAL * n * 2.0 * jelly_amount;
	}
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_normal = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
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
	// top coverage
	{
		float n = fbm3(world_pos * snow_noise_scale) - 0.5;
		float k = smoothstep(1.0 - snow_amount - snow_sharpness, 1.0 - snow_amount + snow_sharpness, world_normal.y + n * snow_noise);
		col.rgb = mix(col.rgb, snow_color.rgb, k);
		rough = mix(rough, snow_roughness, k);
		metal = mix(metal, 0.0, k);
	}
	ALBEDO = col.rgb;
	ROUGHNESS = rough;
	METALLIC = metal;
	SPECULAR = spec;
	EMISSION = emi;
}
