// lcd_pixel_grid · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a Sprite2D, AnimatedSprite2D, TextureRect or any CanvasItem: Material > New ShaderMaterial > Shader > Load
// effects: lcd / pixel grid

shader_type canvas_item;

group_uniforms lcd;
uniform float lcd_cell : hint_range(2.0, 16.0, 0.5) = 3.0;
uniform float lcd_intensity : hint_range(0.0, 1.0, 0.01) = 0.5;
group_uniforms;

varying vec4 vmodulate;

void vertex() {
	// keep the node's modulate, writing COLOR in fragment() would drop it
	vmodulate = COLOR;
}

void fragment() {
	vec2 uv = UV;
	vec2 px = TEXTURE_PIXEL_SIZE;
	vec4 col = texture(TEXTURE, uv);
	// lcd / pixel grid
	{
		float cx = fract(uv.x / px.x / lcd_cell);
		vec3 m = vec3(step(cx, 1.0 / 3.0), step(1.0 / 3.0, cx) * step(cx, 2.0 / 3.0), step(2.0 / 3.0, cx));
		col.rgb = mix(col.rgb, col.rgb * (m * 2.2 + 0.2), lcd_intensity);
	}
	COLOR = col * vmodulate;
}
