// pixelate · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a Sprite2D, AnimatedSprite2D, TextureRect or any CanvasItem: Material > New ShaderMaterial > Shader > Load
// effects: pixelate

shader_type canvas_item;

group_uniforms pixelate;
uniform float pixelate_size : hint_range(1.0, 64.0, 1.0) = 4.0;
group_uniforms;

varying vec4 vmodulate;

void vertex() {
	// keep the node's modulate, writing COLOR in fragment() would drop it
	vmodulate = COLOR;
}

void fragment() {
	vec2 uv = UV;
	vec2 px = TEXTURE_PIXEL_SIZE;
	// pixelate
	{
		vec2 cell = px * max(pixelate_size, 1.0);
		uv = (floor(uv / cell) + 0.5) * cell;
	}
	vec4 col = texture(TEXTURE, uv);
	COLOR = col * vmodulate;
}
