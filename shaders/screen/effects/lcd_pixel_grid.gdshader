// lcd_pixel_grid · made with gdshader.iwascreatedtocreate.com · godot 4.x
// full screen effect: CanvasLayer > ColorRect (anchors Full Rect, mouse filter Ignore) > Material > New ShaderMaterial
// effects: lcd / pixel grid

shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;

group_uniforms lcd;
uniform float lcd_cell : hint_range(2.0, 16.0, 0.5) = 3.0;
uniform float lcd_intensity : hint_range(0.0, 1.0, 0.01) = 0.5;
group_uniforms;

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 px = SCREEN_PIXEL_SIZE;
	vec4 col = textureLod(screen_texture, uv, 0.0);
	// lcd / pixel grid
	{
		float cx = fract(uv.x / px.x / lcd_cell);
		vec3 m = vec3(step(cx, 1.0 / 3.0), step(1.0 / 3.0, cx) * step(cx, 2.0 / 3.0), step(2.0 / 3.0, cx));
		col.rgb = mix(col.rgb, col.rgb * (m * 2.2 + 0.2), lcd_intensity);
	}
	COLOR = col;
}
