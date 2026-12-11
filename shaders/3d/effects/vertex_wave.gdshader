// vertex_wave · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a MeshInstance3D: Surface Material Override (or Material Override) > New ShaderMaterial
// effects: vertex wave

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

// needs a mesh with enough vertices (PlaneMesh: raise subdivide width / depth).
group_uniforms wave3d;
uniform float wave3d_amplitude : hint_range(0.0, 1.0, 0.005) = 0.08;
uniform float wave3d_frequency : hint_range(0.0, 10.0, 0.05) = 1.5;
uniform float wave3d_speed : hint_range(-10.0, 10.0, 0.05) = 2.0;
group_uniforms;

void vertex() {
	// vertex wave
	{
		float ph = VERTEX.x * wave3d_frequency * TAU + TIME * wave3d_speed;
		vec2 kdir = vec2(1.0, 0.0);
		VERTEX.y += sin(ph) * wave3d_amplitude;
		vec2 g = kdir * cos(ph) * wave3d_amplitude * wave3d_frequency * TAU;
		NORMAL = normalize(NORMAL - vec3(g.x, 0.0, g.y) * NORMAL.y);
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
	ALBEDO = col.rgb;
	ROUGHNESS = rough;
	METALLIC = metal;
	SPECULAR = spec;
	EMISSION = emi;
}
