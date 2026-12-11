// mirror_kaleidoscope · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a Sprite2D, AnimatedSprite2D, TextureRect or any CanvasItem: Material > New ShaderMaterial > Shader > Load
// effects: mirror / kaleidoscope

shader_type canvas_item;

varying vec4 vmodulate;

void vertex() {
	// keep the node's modulate, writing COLOR in fragment() would drop it
	vmodulate = COLOR;
}

void fragment() {
	vec2 uv = UV;
	// mirror / kaleidoscope
	{
		uv.x = 0.5 - abs(uv.x - 0.5);
	}
	vec4 col = texture(TEXTURE, uv);
	COLOR = col * vmodulate;
}
