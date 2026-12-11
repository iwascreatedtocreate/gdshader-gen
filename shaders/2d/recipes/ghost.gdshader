// ghost · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a Sprite2D, AnimatedSprite2D, TextureRect or any CanvasItem: Material > New ShaderMaterial > Shader > Load
// effects: float / bob, wave, tint, blink / i-frames

shader_type canvas_item;

group_uniforms bob;
uniform float bob_height : hint_range(0.0, 32.0, 0.5) = 5.0;
uniform float bob_speed : hint_range(0.0, 10.0, 0.05) = 1.4;
uniform float bob_tilt : hint_range(0.0, 30.0, 0.5) = 0.0;
group_uniforms;

group_uniforms wave;
uniform float wave_amplitude : hint_range(0.0, 32.0, 0.25) = 1.5;
uniform float wave_frequency : hint_range(0.0, 20.0, 0.1) = 2.0;
uniform float wave_speed : hint_range(-10.0, 10.0, 0.05) = 3.0;
group_uniforms;

group_uniforms tint;
uniform vec4 tint_color : source_color = vec4(0.6, 0.9, 1.0, 1.0);
uniform float tint_amount : hint_range(0.0, 1.0, 0.01) = 0.7;
group_uniforms;

// flip blink_active from code while the player is invincible.
group_uniforms blink;
uniform bool blink_active = true;
uniform float blink_speed : hint_range(1.0, 40.0, 0.5) = 3.0;
uniform float blink_min_alpha : hint_range(0.0, 1.0, 0.01) = 0.35;
group_uniforms;

varying vec4 vmodulate;

float luma(vec3 c) {
	return dot(c, vec3(0.299, 0.587, 0.114));
}

vec2 rotate2d(vec2 p, float a) {
	float s = sin(a);
	float c = cos(a);
	return vec2(c * p.x - s * p.y, s * p.x + c * p.y);
}

vec4 src_sample(sampler2D tex, vec2 px, float t, vec2 p) {
	vec4 c = texture(tex, p);
	// outside the real texture is empty (the quad got bigger in vertex)
	c *= step(0.0, p.x) * step(p.x, 1.0) * step(0.0, p.y) * step(p.y, 1.0);
	return c;
}

void vertex() {
	// grow the quad so effects can draw outside the sprite
	vec2 tex_size = 1.0 / TEXTURE_PIXEL_SIZE;
	VERTEX += (UV * 2.0 - 1.0) * 4.0;
	UV = (UV - 0.5) * (tex_size + 8.0) / tex_size + 0.5;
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
	vec2 px = TEXTURE_PIXEL_SIZE;
	// wave
	{
		float w = TIME * wave_speed;
		uv.x += sin(uv.y * wave_frequency * TAU + w) * wave_amplitude * px.x;
	}
	vec4 col = src_sample(TEXTURE, px, TIME, uv);
	// tint
	{
		col.rgb = mix(col.rgb, clamp(tint_color.rgb * (luma(col.rgb) / max(luma(tint_color.rgb), 0.001)), 0.0, 1.0), tint_amount * tint_color.a);
	}
	// blink / i-frames
	{
		float f = 0.5 + 0.5 * sin(TIME * blink_speed);
		col.a *= blink_active ? mix(blink_min_alpha, 1.0, f) : 1.0;
	}
	COLOR = col * vmodulate;
}
