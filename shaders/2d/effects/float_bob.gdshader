// float_bob · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a Sprite2D, AnimatedSprite2D, TextureRect or any CanvasItem: Material > New ShaderMaterial > Shader > Load
// effects: float / bob

shader_type canvas_item;

group_uniforms bob;
uniform float bob_height : hint_range(0.0, 32.0, 0.5) = 4.0;
uniform float bob_speed : hint_range(0.0, 10.0, 0.05) = 2.0;
uniform float bob_tilt : hint_range(0.0, 30.0, 0.5) = 0.0;
group_uniforms;

varying vec4 vmodulate;

vec2 rotate2d(vec2 p, float a) {
	float s = sin(a);
	float c = cos(a);
	return vec2(c * p.x - s * p.y, s * p.x + c * p.y);
}

void vertex() {
	// float / bob
	{
		VERTEX = rotate2d(VERTEX, sin(TIME * bob_speed * 0.5) * radians(bob_tilt));
		VERTEX.y += sin(TIME * bob_speed) * bob_height;
	}
	// keep the node's modulate, writing COLOR in fragment() would drop it
	vmodulate = COLOR;
}

void fragment() {
	vec2 uv = UV;
	vec4 col = texture(TEXTURE, uv);
	COLOR = col * vmodulate;
}
