// toon · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a MeshInstance3D: Surface Material Override (or Material Override) > New ShaderMaterial
// effects: toon shading, outline pass

shader_type spatial;

group_uniforms surface;
uniform vec4 surface_albedo : source_color = vec4(0.95, 0.55, 0.35, 1.0);
uniform float surface_roughness : hint_range(0.0, 1.0, 0.01) = 0.8;
uniform float surface_metallic : hint_range(0.0, 1.0, 0.01) = 0.0;
uniform float surface_specular : hint_range(0.0, 1.0, 0.01) = 0.5;
uniform vec4 surface_emission : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform float surface_emission_energy : hint_range(0.0, 16.0, 0.05) = 1.0;
uniform bool surface_vertex_color = false;
group_uniforms;

group_uniforms toon;
uniform float toon_offset : hint_range(-0.5, 0.5, 0.01) = 0.0;
uniform float toon_smoothness : hint_range(0.0, 0.2, 0.002) = 0.02;
/** Only from directional lights */
uniform vec4 toon_shadow : source_color = vec4(0.38, 0.42, 0.6, 1.0);
uniform float toon_gloss : hint_range(1.0, 256.0, 1.0) = 40.0;
uniform float toon_spec_strength : hint_range(0.0, 2.0, 0.01) = 0.5;
uniform float toon_rim_amount : hint_range(0.0, 1.0, 0.01) = 0.72;
uniform vec4 toon_rim_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float toon_rim_strength : hint_range(0.0, 2.0, 0.01) = 0.4;
group_uniforms;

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
	ALBEDO = col.rgb;
	ROUGHNESS = rough;
	METALLIC = metal;
	SPECULAR = spec;
	EMISSION = emi;
}

void light() {
	float ndl = clamp(dot(NORMAL, LIGHT), 0.0, 1.0) * ATTENUATION;
	float q = 0.0;
	for (int i = 0; i < 1; i++) {
		float e = (float(i) + 1.0) / 2.0 + toon_offset;
		q += smoothstep(e - toon_smoothness, e + toon_smoothness + 0.0001, ndl);
	}
	q /= 1.0;
	vec3 lit = LIGHT_IS_DIRECTIONAL ? mix(toon_shadow.rgb, vec3(1.0), q) : vec3(q);
	DIFFUSE_LIGHT += lit * LIGHT_COLOR / PI;
	vec3 h = normalize(LIGHT + VIEW);
	float sp = pow(max(dot(NORMAL, h), 0.0), toon_gloss) * step(0.001, q);
	sp = smoothstep(0.5 - toon_smoothness, 0.5 + toon_smoothness + 0.0001, sp);
	SPECULAR_LIGHT += sp * toon_spec_strength * LIGHT_COLOR / PI;
	float rim = (1.0 - max(dot(VIEW, NORMAL), 0.0)) * pow(ndl, 0.3);
	rim = smoothstep(toon_rim_amount - 0.01, toon_rim_amount + 0.01, rim);
	SPECULAR_LIGHT += rim * toon_rim_strength * toon_rim_color.rgb * LIGHT_COLOR / PI;
}
