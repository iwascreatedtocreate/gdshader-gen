// letterbox · made with gdshader.iwascreatedtocreate.com · godot 4.x
// full screen effect: CanvasLayer > ColorRect (anchors Full Rect, mouse filter Ignore) > Material > New ShaderMaterial
// effects: letterbox

shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;

// tween letterbox_size from 0 when a cutscene starts.
group_uniforms letterbox;
uniform float letterbox_size : hint_range(0.0, 0.5, 0.005) = 0.11;
uniform vec4 letterbox_color : source_color = vec4(0.0, 0.0, 0.0, 1.0);
group_uniforms;

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 buv = uv;
	vec4 col = textureLod(screen_texture, uv, 0.0);
	// letterbox
	{
		float bar = max(step(buv.y, letterbox_size), step(1.0 - letterbox_size, buv.y));
		col.rgb = mix(col.rgb, letterbox_color.rgb, bar * letterbox_color.a);
	}
	COLOR = col;
}
