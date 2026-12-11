// ps1 · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a MeshInstance3D: Surface Material Override (or Material Override) > New ShaderMaterial
// effects: ps1 vertex snap, uv pixelate, posterize, dither

shader_type spatial;

group_uniforms surface;
uniform vec4 surface_albedo : source_color = vec4(0.82, 0.84, 0.88, 1.0);
uniform sampler2D surface_texture : source_color, filter_linear_mipmap, repeat_enable;
uniform vec2 surface_uv_scale = vec2(1.0, 1.0);
uniform float surface_roughness : hint_range(0.0, 1.0, 0.01) = 0.55;
uniform float surface_metallic : hint_range(0.0, 1.0, 0.01) = 0.0;
uniform float surface_specular : hint_range(0.0, 1.0, 0.01) = 0.5;
uniform vec4 surface_emission : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform float surface_emission_energy : hint_range(0.0, 16.0, 0.05) = 1.0;
uniform bool surface_vertex_color = false;
group_uniforms;

group_uniforms snap;
uniform float snap_resolution : hint_range(16.0, 640.0, 1.0) = 90.0;
group_uniforms;

group_uniforms uvpixel;
uniform float uvpixel_resolution : hint_range(2.0, 512.0, 1.0) = 32.0;
group_uniforms;

group_uniforms posterize;
uniform float posterize_levels : hint_range(2.0, 32.0, 1.0) = 12.0;
group_uniforms;

group_uniforms dither;
uniform float dither_levels : hint_range(2.0, 16.0, 1.0) = 24.0;
uniform float dither_scale : hint_range(1.0, 8.0, 1.0) = 1.0;
uniform float dither_strength : hint_range(0.0, 1.0, 0.01) = 0.6;
group_uniforms;

float bayer2(vec2 a) {
	a = floor(a);
	return fract(a.x / 2.0 + a.y * a.y * 0.75);
}

float bayer4(vec2 a) {
	return bayer2(0.5 * a) * 0.25 + bayer2(a);
}

void vertex() {
	// ps1 vertex snap
	{
		POSITION = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
		POSITION.xy = round(POSITION.xy / POSITION.w * snap_resolution) / snap_resolution * POSITION.w;
	}
}

void fragment() {
	vec2 uv = UV;
	// uv pixelate
	{
		uv = (floor(uv * uvpixel_resolution) + 0.5) / uvpixel_resolution;
	}
	vec4 col = surface_albedo;
	col *= texture(surface_texture, uv * surface_uv_scale);
	if (surface_vertex_color) {
		col *= COLOR;
	}
	vec3 emi = surface_emission.rgb * surface_emission_energy;
	float rough = surface_roughness;
	float metal = surface_metallic;
	float spec = surface_specular;
	// posterize
	{
		float lv = max(posterize_levels - 1.0, 1.0);
		col.rgb = floor(col.rgb * lv + 0.5) / lv;
	}
	// dither
	{
		float lv = max(dither_levels - 1.0, 1.0);
		float bd = (bayer4(floor(FRAGCOORD.xy / dither_scale)) - 0.5) * dither_strength;
		col.rgb = clamp(floor(col.rgb * lv + 0.5 + bd) / lv, 0.0, 1.0);
	}
	ALBEDO = col.rgb;
	ROUGHNESS = rough;
	METALLIC = metal;
	SPECULAR = spec;
	EMISSION = emi;
}
