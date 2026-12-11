// tilt_shift · made with gdshader.iwascreatedtocreate.com · godot 4.x
// full screen effect: CanvasLayer > ColorRect (anchors Full Rect, mouse filter Ignore) > Material > New ShaderMaterial
// effects: tilt shift

shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;

group_uniforms tiltshift;
uniform float tiltshift_focus : hint_range(0.0, 1.0, 0.01) = 0.55;
uniform float tiltshift_band : hint_range(0.0, 0.5, 0.01) = 0.12;
uniform float tiltshift_radius : hint_range(0.0, 16.0, 0.25) = 6.0;
group_uniforms;

vec4 src_sample(vec2 px, float t, vec2 p) {
	return textureLod(screen_texture, p, 0.0);
}

// tilt shift
vec4 fx_tiltshift(vec2 px, float t, vec2 p) {
	float k = smoothstep(tiltshift_band, tiltshift_band + 0.25, abs(p.y - tiltshift_focus));
	vec4 acc = vec4(0.0);
	float wsum = 0.0;
	for (int x = -3; x <= 3; x++) {
		for (int y = -3; y <= 3; y++) {
			vec2 o = vec2(float(x), float(y)) / 3.0;
			float w = exp(-dot(o, o) * 2.0);
			acc += src_sample(px, t, p + o * tiltshift_radius * k * px) * w;
			wsum += w;
		}
	}
	return acc / wsum;
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 px = SCREEN_PIXEL_SIZE;
	vec4 col = fx_tiltshift(px, TIME, uv);
	COLOR = col;
}
