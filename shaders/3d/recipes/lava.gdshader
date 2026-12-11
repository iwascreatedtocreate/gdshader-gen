// lava · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a MeshInstance3D: Surface Material Override (or Material Override) > New ShaderMaterial
// effects: noise wobble, procedural noise

shader_type spatial;

group_uniforms surface;
uniform vec4 surface_albedo : source_color = vec4(0.82, 0.84, 0.88, 1.0);
uniform float surface_roughness : hint_range(0.0, 1.0, 0.01) = 0.9;
uniform float surface_metallic : hint_range(0.0, 1.0, 0.01) = 0.0;
uniform float surface_specular : hint_range(0.0, 1.0, 0.01) = 0.5;
uniform vec4 surface_emission : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform float surface_emission_energy : hint_range(0.0, 16.0, 0.05) = 1.0;
uniform bool surface_vertex_color = false;
group_uniforms;

group_uniforms jelly;
uniform float jelly_amount : hint_range(0.0, 0.5, 0.005) = 0.03;
uniform float jelly_scale : hint_range(0.1, 10.0, 0.05) = 1.5;
uniform float jelly_speed : hint_range(0.0, 4.0, 0.01) = 0.4;
group_uniforms;

group_uniforms noisemat;
uniform vec4 noisemat_a : source_color = vec4(0.12, 0.02, 0.0, 1.0);
uniform vec4 noisemat_b : source_color = vec4(1.0, 0.42, 0.05, 1.0);
uniform float noisemat_scale : hint_range(0.1, 20.0, 0.05) = 2.5;
uniform float noisemat_speed : hint_range(0.0, 2.0, 0.01) = 0.25;
uniform float noisemat_warp : hint_range(0.0, 3.0, 0.01) = 0.8;
uniform float noisemat_contrast : hint_range(0.2, 5.0, 0.05) = 1.8;
uniform float noisemat_energy : hint_range(0.0, 10.0, 0.05) = 2.5;
group_uniforms;

varying vec3 local_pos;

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
	// procedural noise
	{
		vec3 P = local_pos * noisemat_scale;
		float tt = TIME * noisemat_speed;
		float w = fbm3(P + vec3(0.0, tt, 0.0));
		float n = fbm3(P + vec3(w * noisemat_warp, tt * 0.7, -tt * 0.3));
		n = clamp((n - 0.5) * noisemat_contrast + 0.5, 0.0, 1.0);
		col.rgb = mix(noisemat_a.rgb, noisemat_b.rgb, n);
		emi += noisemat_b.rgb * n * n * noisemat_energy;
	}
	ALBEDO = col.rgb;
	ROUGHNESS = rough;
	METALLIC = metal;
	SPECULAR = spec;
	EMISSION = emi;
}
