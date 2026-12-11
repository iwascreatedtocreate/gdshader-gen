// miniature · made with gdshader.iwascreatedtocreate.com · godot 4.x
// full screen effect: CanvasLayer > ColorRect (anchors Full Rect, mouse filter Ignore) > Material > New ShaderMaterial
// effects: tilt shift, brightness / contrast / saturation

shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;

group_uniforms tiltshift;
uniform float tiltshift_focus : hint_range(0.0, 1.0, 0.01) = 0.55;
uniform float tiltshift_band : hint_range(0.0, 0.5, 0.01) = 0.12;
uniform float tiltshift_radius : hint_range(0.0, 16.0, 0.25) = 6.0;
group_uniforms;

group_uniforms adjust;
uniform float adjust_brightness : hint_range(-1.0, 1.0, 0.01) = 0.0;
uniform float adjust_contrast : hint_range(0.0, 3.0, 0.01) = 1.1;
uniform float adjust_saturation : hint_range(0.0, 3.0, 0.01) = 1.4;
uniform float adjust_exposure : hint_range(-3.0, 3.0, 0.05) = 0.0;
uniform float adjust_gamma : hint_range(0.2, 3.0, 0.01) = 1.0;
group_uniforms;

float luma(vec3 c) {
	return dot(c, vec3(0.299, 0.587, 0.114));
}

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
	// brightness / contrast / saturation
	{
		col.rgb *= exp2(adjust_exposure);
		col.rgb += adjust_brightness;
		col.rgb = (col.rgb - 0.5) * adjust_contrast + 0.5;
		col.rgb = mix(vec3(luma(col.rgb)), col.rgb, adjust_saturation);
		col.rgb = pow(max(col.rgb, vec3(0.0)), vec3(1.0 / adjust_gamma));
	}
	COLOR = col;
}
