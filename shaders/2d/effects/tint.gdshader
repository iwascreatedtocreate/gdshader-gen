// tint · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a Sprite2D, AnimatedSprite2D, TextureRect or any CanvasItem: Material > New ShaderMaterial > Shader > Load
// effects: tint

shader_type canvas_item;

group_uniforms tint;
uniform vec4 tint_color : source_color = vec4(1.0, 0.55, 0.2, 1.0);
uniform float tint_amount : hint_range(0.0, 1.0, 0.01) = 0.5;
group_uniforms;

varying vec4 vmodulate;

float luma(vec3 c) {
	return dot(c, vec3(0.299, 0.587, 0.114));
}

void vertex() {
	// keep the node's modulate, writing COLOR in fragment() would drop it
	vmodulate = COLOR;
}

void fragment() {
	vec2 uv = UV;
	vec4 col = texture(TEXTURE, uv);
	// tint
	{
		col.rgb = mix(col.rgb, clamp(tint_color.rgb * (luma(col.rgb) / max(luma(tint_color.rgb), 0.001)), 0.0, 1.0), tint_amount * tint_color.a);
	}
	COLOR = col * vmodulate;
}
