// burn_away · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a MeshInstance3D: Surface Material Override (or Material Override) > New ShaderMaterial
// effects: dissolve

shader_type spatial;
render_mode cull_disabled;

group_uniforms surface;
uniform vec4 surface_albedo : source_color = vec4(0.75, 0.72, 0.68, 1.0);
uniform float surface_roughness : hint_range(0.0, 1.0, 0.01) = 0.55;
uniform float surface_metallic : hint_range(0.0, 1.0, 0.01) = 0.0;
uniform float surface_specular : hint_range(0.0, 1.0, 0.01) = 0.5;
uniform vec4 surface_emission : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform float surface_emission_energy : hint_range(0.0, 16.0, 0.05) = 1.0;
uniform bool surface_vertex_color = false;
group_uniforms;

// tween dissolve3d_amount from code. turn cull to disabled in settings to see the inside while it burns.
group_uniforms dissolve3d;
uniform float dissolve3d_amount : hint_range(0.0, 1.0, 0.005) = 0.4;
uniform float dissolve3d_scale : hint_range(0.2, 20.0, 0.1) = 3.0;
uniform float dissolve3d_edge : hint_range(0.0, 0.3, 0.005) = 0.05;
uniform vec4 dissolve3d_edge_color : source_color = vec4(1.0, 0.45, 0.1, 1.0);
uniform float dissolve3d_edge_energy : hint_range(0.0, 16.0, 0.1) = 4.0;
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
	// dissolve
	{
		float n = fbm3(local_pos * dissolve3d_scale);
		float cut = dissolve3d_amount * (1.0 + dissolve3d_edge) - dissolve3d_edge;
		if (n < cut) {
			discard;
		}
		float e = (1.0 - step(cut + dissolve3d_edge, n)) * step(0.001, dissolve3d_amount);
		col.rgb = mix(col.rgb, dissolve3d_edge_color.rgb, e);
		emi += dissolve3d_edge_color.rgb * dissolve3d_edge_energy * e;
	}
	ALBEDO = col.rgb;
	ROUGHNESS = rough;
	METALLIC = metal;
	SPECULAR = spec;
	EMISSION = emi;
}
