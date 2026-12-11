// blur · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a Sprite2D, AnimatedSprite2D, TextureRect or any CanvasItem: Material > New ShaderMaterial > Shader > Load
// effects: blur

shader_type canvas_item;

group_uniforms blur;
uniform float blur_radius : hint_range(0.0, 24.0, 0.25) = 3.0;
group_uniforms;

varying vec4 vmodulate;

vec4 src_sample(sampler2D tex, vec2 px, float t, vec2 p) {
	vec4 c = texture(tex, p);
	// outside the real texture is empty (the quad got bigger in vertex)
	c *= step(0.0, p.x) * step(p.x, 1.0) * step(0.0, p.y) * step(p.y, 1.0);
	return c;
}

// blur
vec4 fx_blur(sampler2D tex, vec2 px, float t, vec2 p) {
	vec4 acc = vec4(0.0);
	float wsum = 0.0;
	for (int x = -3; x <= 3; x++) {
		for (int y = -3; y <= 3; y++) {
			vec2 o = vec2(float(x), float(y)) / 3.0;
			float w = exp(-dot(o, o) * 2.0);
			vec4 c = src_sample(tex, px, t, p + o * blur_radius * px);
			acc += vec4(c.rgb * c.a, c.a) * w;
			wsum += w;
		}
	}
	acc /= wsum;
	return vec4(acc.a > 0.0 ? acc.rgb / acc.a : vec3(0.0), acc.a);
}

void vertex() {
	// grow the quad so effects can draw outside the sprite
	vec2 tex_size = 1.0 / TEXTURE_PIXEL_SIZE;
	VERTEX += (UV * 2.0 - 1.0) * 3.0;
	UV = (UV - 0.5) * (tex_size + 6.0) / tex_size + 0.5;
	// keep the node's modulate, writing COLOR in fragment() would drop it
	vmodulate = COLOR;
}

void fragment() {
	vec2 uv = UV;
	vec2 px = TEXTURE_PIXEL_SIZE;
	vec4 col = fx_blur(TEXTURE, px, TIME, uv);
	COLOR = col * vmodulate;
}
