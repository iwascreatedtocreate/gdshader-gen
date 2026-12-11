// mirror_kaleidoscope · made with gdshader.iwascreatedtocreate.com · godot 4.x
// full screen effect: CanvasLayer > ColorRect (anchors Full Rect, mouse filter Ignore) > Material > New ShaderMaterial
// effects: mirror / kaleidoscope

shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;


void fragment() {
	vec2 uv = SCREEN_UV;
	// mirror / kaleidoscope
	{
		uv.x = 0.5 - abs(uv.x - 0.5);
	}
	vec4 col = textureLod(screen_texture, uv, 0.0);
	COLOR = col;
}
