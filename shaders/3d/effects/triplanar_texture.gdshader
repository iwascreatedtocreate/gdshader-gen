// triplanar_texture · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a MeshInstance3D: Surface Material Override (or Material Override) > New ShaderMaterial
// effects: triplanar texture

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

group_uniforms triplanar;
uniform sampler2D triplanar_texture : source_color, filter_linear_mipmap, repeat_enable;
uniform float triplanar_scale : hint_range(0.05, 10.0, 0.05) = 1.0;
uniform float triplanar_sharpness : hint_range(1.0, 16.0, 0.5) = 4.0;
uniform float triplanar_amount : hint_range(0.0, 1.0, 0.01) = 1.0;
group_uniforms;

varying vec3 world_pos;
varying vec3 world_normal;

void vertex() {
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
	// triplanar texture
	{
		vec3 P = world_pos * triplanar_scale;
		vec3 w = pow(abs(world_normal), vec3(triplanar_sharpness));
		w /= w.x + w.y + w.z;
		vec4 t = texture(triplanar_texture, P.zy) * w.x + texture(triplanar_texture, P.xz) * w.y + texture(triplanar_texture, P.xy) * w.z;
		col.rgb *= mix(vec3(1.0), t.rgb, triplanar_amount);
	}
	ALBEDO = col.rgb;
	ROUGHNESS = rough;
	METALLIC = metal;
	SPECULAR = spec;
	EMISSION = emi;
}
