// edge_fade · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a Sprite2D, AnimatedSprite2D, TextureRect or any CanvasItem: Material > New ShaderMaterial > Shader > Load
// effects: edge fade

shader_type canvas_item;

group_uniforms fade;
uniform float fade_start : hint_range(0.0, 1.0, 0.01) = 0.4;
uniform float fade_end : hint_range(0.0, 1.0, 0.01) = 1.0;
group_uniforms;

varying vec4 vmodulate;

void vertex() {
	// keep the node's modulate, writing COLOR in fragment() would drop it
	vmodulate = COLOR;
}

void fragment() {
	vec2 uv = UV;
	vec4 col = texture(TEXTURE, uv);
	// edge fade
	{
		col.a *= 1.0 - smoothstep(fade_start, fade_end, uv.y);
	}
	COLOR = col * vmodulate;
}
