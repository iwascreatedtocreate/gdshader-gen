// outline_pass_outline · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a MeshInstance3D: Surface Material Override (or Material Override) > New ShaderMaterial
// effects: outline pass
// outline pass: goes into the main material's Next Pass

shader_type spatial;
render_mode unshaded, cull_front;

// copying only the main .gdshader leaves the outline out: copy the outline tab too and put it in Next Pass.
group_uniforms outline3d;
uniform vec4 outline3d_color : source_color = vec4(0.03, 0.03, 0.06, 1.0);
uniform float outline3d_width : hint_range(0.0, 12.0, 0.1) = 3.0;
group_uniforms;

void vertex() {
	// grow
	{
		vec4 clip = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
		vec3 vn = mat3(MODELVIEW_MATRIX) * NORMAL;
		vec2 dir = (PROJECTION_MATRIX * vec4(vn, 0.0)).xy;
		clip.xy += normalize(dir + vec2(0.00001)) * outline3d_width * 2.0 / VIEWPORT_SIZE * clip.w;
		POSITION = clip;
	}
}

void fragment() {
	ALBEDO = outline3d_color.rgb;
}
