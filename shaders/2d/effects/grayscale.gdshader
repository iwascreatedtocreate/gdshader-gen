// grayscale · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a Sprite2D, AnimatedSprite2D, TextureRect or any CanvasItem: Material > New ShaderMaterial > Shader > Load
// effects: grayscale

shader_type canvas_item;

group_uniforms grayscale;
uniform float grayscale_amount : hint_range(0.0, 1.0, 0.01) = 1.0;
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
	// grayscale
	{
		col.rgb = mix(col.rgb, vec3(luma(col.rgb)), grayscale_amount);
	}
	COLOR = col * vmodulate;
}
