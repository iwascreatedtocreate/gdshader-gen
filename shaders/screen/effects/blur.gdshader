// blur · made with gdshader.iwascreatedtocreate.com · godot 4.x
// full screen effect: CanvasLayer > ColorRect (anchors Full Rect, mouse filter Ignore) > Material > New ShaderMaterial
// effects: blur

shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;

group_uniforms blur;
uniform float blur_radius : hint_range(0.0, 24.0, 0.25) = 3.0;
group_uniforms;

vec4 src_sample(vec2 px, float t, vec2 p) {
	return textureLod(screen_texture, p, 0.0);
}

// blur
vec4 fx_blur(vec2 px, float t, vec2 p) {
	vec4 acc = vec4(0.0);
	float wsum = 0.0;
	for (int x = -3; x <= 3; x++) {
		for (int y = -3; y <= 3; y++) {
			vec2 o = vec2(float(x), float(y)) / 3.0;
			float w = exp(-dot(o, o) * 2.0);
			vec4 c = src_sample(px, t, p + o * blur_radius * px);
			acc += vec4(c.rgb * c.a, c.a) * w;
			wsum += w;
		}
	}
	acc /= wsum;
	return vec4(acc.a > 0.0 ? acc.rgb / acc.a : vec3(0.0), acc.a);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 px = SCREEN_PIXEL_SIZE;
	vec4 col = fx_blur(px, TIME, uv);
	COLOR = col;
}
