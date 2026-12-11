// pixelate · made with gdshader.iwascreatedtocreate.com · godot 4.x
// full screen effect: CanvasLayer > ColorRect (anchors Full Rect, mouse filter Ignore) > Material > New ShaderMaterial
// effects: pixelate

shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;

group_uniforms pixelate;
uniform float pixelate_size : hint_range(1.0, 64.0, 1.0) = 4.0;
group_uniforms;

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 px = SCREEN_PIXEL_SIZE;
	// pixelate
	{
		vec2 cell = px * max(pixelate_size, 1.0);
		uv = (floor(uv / cell) + 0.5) * cell;
	}
	vec4 col = textureLod(screen_texture, uv, 0.0);
	COLOR = col;
}
