// posterize · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a Sprite2D, AnimatedSprite2D, TextureRect or any CanvasItem: Material > New ShaderMaterial > Shader > Load
// effects: posterize

shader_type canvas_item;

group_uniforms posterize;
uniform float posterize_levels : hint_range(2.0, 32.0, 1.0) = 5.0;
group_uniforms;

varying vec4 vmodulate;

void vertex() {
	// keep the node's modulate, writing COLOR in fragment() would drop it
	vmodulate = COLOR;
}

void fragment() {
	vec2 uv = UV;
	vec4 col = texture(TEXTURE, uv);
	// posterize
	{
		float lv = max(posterize_levels - 1.0, 1.0);
		col.rgb = floor(col.rgb * lv + 0.5) / lv;
	}
	COLOR = col * vmodulate;
}
