// brightness_contrast_saturation · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a MeshInstance3D: Surface Material Override (or Material Override) > New ShaderMaterial
// effects: brightness / contrast / saturation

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

group_uniforms adjust;
uniform float adjust_brightness : hint_range(-1.0, 1.0, 0.01) = 0.0;
uniform float adjust_contrast : hint_range(0.0, 3.0, 0.01) = 1.0;
uniform float adjust_saturation : hint_range(0.0, 3.0, 0.01) = 1.0;
uniform float adjust_exposure : hint_range(-3.0, 3.0, 0.05) = 0.0;
uniform float adjust_gamma : hint_range(0.2, 3.0, 0.01) = 1.0;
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
	// brightness / contrast / saturation
	{
		col.rgb *= exp2(adjust_exposure);
		col.rgb += adjust_brightness;
		col.rgb = (col.rgb - 0.5) * adjust_contrast + 0.5;
		col.rgb = mix(vec3(luma(col.rgb)), col.rgb, adjust_saturation);
		col.rgb = pow(max(col.rgb, vec3(0.0)), vec3(1.0 / adjust_gamma));
	}
	ALBEDO = col.rgb;
	ROUGHNESS = rough;
	METALLIC = metal;
	SPECULAR = spec;
	EMISSION = emi;
}
