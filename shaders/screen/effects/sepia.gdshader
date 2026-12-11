// sepia · made with gdshader.iwascreatedtocreate.com · godot 4.x
// full screen effect: CanvasLayer > ColorRect (anchors Full Rect, mouse filter Ignore) > Material > New ShaderMaterial
// effects: sepia

shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;

group_uniforms sepia;
uniform float sepia_amount : hint_range(0.0, 1.0, 0.01) = 1.0;
group_uniforms;

void fragment() {
	vec2 uv = SCREEN_UV;
	vec4 col = textureLod(screen_texture, uv, 0.0);
	// sepia
	{
		vec3 sp = vec3(dot(col.rgb, vec3(0.393, 0.769, 0.189)), dot(col.rgb, vec3(0.349, 0.686, 0.168)), dot(col.rgb, vec3(0.272, 0.534, 0.131)));
		col.rgb = mix(col.rgb, min(sp, vec3(1.0)), sepia_amount);
	}
	COLOR = col;
}
