// posterize · made with gdshader.iwascreatedtocreate.com · godot 4.x
// full screen effect: CanvasLayer > ColorRect (anchors Full Rect, mouse filter Ignore) > Material > New ShaderMaterial
// effects: posterize

shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;

group_uniforms posterize;
uniform float posterize_levels : hint_range(2.0, 32.0, 1.0) = 5.0;
group_uniforms;

void fragment() {
	vec2 uv = SCREEN_UV;
	vec4 col = textureLod(screen_texture, uv, 0.0);
	// posterize
	{
		float lv = max(posterize_levels - 1.0, 1.0);
		col.rgb = floor(col.rgb * lv + 0.5) / lv;
	}
	COLOR = col;
}
