// prototype_grid · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a MeshInstance3D: Surface Material Override (or Material Override) > New ShaderMaterial
// effects: prototype grid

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

group_uniforms grid;
uniform vec4 grid_base : source_color = vec4(0.36, 0.39, 0.44, 1.0);
uniform vec4 grid_line : source_color = vec4(0.86, 0.9, 0.95, 1.0);
uniform float grid_cell : hint_range(0.1, 10.0, 0.05) = 1.0;
uniform float grid_width : hint_range(0.0, 0.3, 0.005) = 0.04;
/** 1 turns them off */
uniform float grid_sub : hint_range(1.0, 10.0, 1.0) = 4.0;
uniform bool grid_checker = true;
group_uniforms;

varying vec3 world_pos;
varying vec3 world_normal;

float grid_lines(vec2 p, float w, vec2 aa) {
	vec2 f = abs(fract(p + 0.5) - 0.5);
	vec2 l = 1.0 - smoothstep(vec2(w * 0.5), vec2(w * 0.5) + aa, f);
	return max(l.x, l.y);
}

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
	// prototype grid
	{
		vec3 P = world_pos / grid_cell;
		vec3 w = pow(abs(world_normal), vec3(8.0));
		w /= w.x + w.y + w.z;
		vec2 pa = P.zy;
		vec2 pb = P.xz;
		vec2 pc = P.xy;
		float line = grid_lines(pa, grid_width, fwidth(pa)) * w.x + grid_lines(pb, grid_width, fwidth(pb)) * w.y + grid_lines(pc, grid_width, fwidth(pc)) * w.z;
		vec2 sa = pa * grid_sub;
		vec2 sb = pb * grid_sub;
		vec2 sc = pc * grid_sub;
		float subl = grid_lines(sa, grid_width, fwidth(sa)) * w.x + grid_lines(sb, grid_width, fwidth(sb)) * w.y + grid_lines(sc, grid_width, fwidth(sc)) * w.z;
		subl *= step(1.5, grid_sub) * 0.35;
		vec3 cp = floor(P - world_normal * 0.01);
		float chk = grid_checker ? mod(cp.x + cp.y + cp.z, 2.0) : 0.0;
		vec3 b = mix(grid_base.rgb, grid_base.rgb * 0.82, chk);
		col.rgb = mix(b, grid_line.rgb, clamp(max(line, subl), 0.0, 1.0));
	}
	ALBEDO = col.rgb;
	ROUGHNESS = rough;
	METALLIC = metal;
	SPECULAR = spec;
	EMISSION = emi;
}
