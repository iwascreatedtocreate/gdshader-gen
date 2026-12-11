// wave · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a Sprite2D, AnimatedSprite2D, TextureRect or any CanvasItem: Material > New ShaderMaterial > Shader > Load
// effects: wave

shader_type canvas_item;

group_uniforms wave;
uniform float wave_amplitude : hint_range(0.0, 32.0, 0.25) = 4.0;
uniform float wave_frequency : hint_range(0.0, 20.0, 0.1) = 3.0;
uniform float wave_speed : hint_range(-10.0, 10.0, 0.05) = 2.0;
group_uniforms;

varying vec4 vmodulate;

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
	COLOR = col * vmodulate;
}
