// directional_blur · made with gdshader.iwascreatedtocreate.com · godot 4.x
// full screen effect: CanvasLayer > ColorRect (anchors Full Rect, mouse filter Ignore) > Material > New ShaderMaterial
// effects: directional blur

shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;

group_uniforms motionblur;
uniform float motionblur_angle : hint_range(-180.0, 180.0, 1.0) = 0.0;
uniform float motionblur_length : hint_range(0.0, 64.0, 0.5) = 14.0;
group_uniforms;

vec4 src_sample(vec2 px, float t, vec2 p) {
	return textureLod(screen_texture, p, 0.0);
}

// directional blur
vec4 fx_motionblur(vec2 px, float t, vec2 p) {
	vec2 dir = vec2(cos(radians(motionblur_angle)), sin(radians(motionblur_angle))) * motionblur_length * px;
	vec4 acc = vec4(0.0);
	for (int i = 0; i < 16; i++) {
		vec4 c = src_sample(px, t, p + dir * (float(i) / 16.0 - 0.5));
		acc += vec4(c.rgb * c.a, c.a);
	}
	acc /= 16.0;
	return vec4(acc.a > 0.0 ? acc.rgb / acc.a : vec3(0.0), acc.a);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 px = SCREEN_PIXEL_SIZE;
	vec4 col = fx_motionblur(px, TIME, uv);
	COLOR = col;
}
