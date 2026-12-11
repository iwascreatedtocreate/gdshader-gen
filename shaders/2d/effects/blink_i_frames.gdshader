// blink_i_frames · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a Sprite2D, AnimatedSprite2D, TextureRect or any CanvasItem: Material > New ShaderMaterial > Shader > Load
// effects: blink / i-frames

shader_type canvas_item;

// flip blink_active from code while the player is invincible.
group_uniforms blink;
uniform bool blink_active = true;
uniform float blink_speed : hint_range(1.0, 40.0, 0.5) = 10.0;
uniform float blink_min_alpha : hint_range(0.0, 1.0, 0.01) = 0.2;
group_uniforms;

varying vec4 vmodulate;

void vertex() {
	// keep the node's modulate, writing COLOR in fragment() would drop it
	vmodulate = COLOR;
}

void fragment() {
	vec2 uv = UV;
	vec4 col = texture(TEXTURE, uv);
	// blink / i-frames
	{
		float f = step(0.5, fract(TIME * blink_speed * 0.5));
		col.a *= blink_active ? mix(blink_min_alpha, 1.0, f) : 1.0;
	}
	COLOR = col * vmodulate;
}
