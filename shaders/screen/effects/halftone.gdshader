// halftone · made with gdshader.iwascreatedtocreate.com · godot 4.x
// full screen effect: CanvasLayer > ColorRect (anchors Full Rect, mouse filter Ignore) > Material > New ShaderMaterial
// effects: halftone

shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;

group_uniforms halftone;
uniform float halftone_cell : hint_range(3.0, 40.0, 0.5) = 8.0;
uniform float halftone_angle : hint_range(0.0, 90.0, 1.0) = 45.0;
uniform vec4 halftone_ink : source_color = vec4(0.08, 0.09, 0.14, 1.0);
uniform vec4 halftone_paper : source_color = vec4(0.98, 0.95, 0.86, 1.0);
group_uniforms;

float luma(vec3 c) {
	return dot(c, vec3(0.299, 0.587, 0.114));
}

vec2 rotate2d(vec2 p, float a) {
	float s = sin(a);
	float c = cos(a);
	return vec2(c * p.x - s * p.y, s * p.x + c * p.y);
}

vec4 src_sample(vec2 px, float t, vec2 p) {
	return textureLod(screen_texture, p, 0.0);
}

// halftone
vec4 fx_halftone(vec2 px, float t, vec2 p) {
	float ang = radians(halftone_angle);
	vec2 q = rotate2d(p / px, ang) / halftone_cell;
	vec2 cc = floor(q) + 0.5;
	vec4 c = src_sample(px, t, rotate2d(cc * halftone_cell, -ang) * px);
	float l = luma(c.rgb);
	float r = sqrt(clamp(1.0 - l, 0.0, 1.0)) * 0.72;
	float aa = 1.0 / halftone_cell;
	float d = 1.0 - smoothstep(r - aa, r + aa, length(q - cc));
	return vec4(mix(halftone_paper.rgb, halftone_ink.rgb, d), src_sample(px, t, p).a);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 px = SCREEN_PIXEL_SIZE;
	vec4 col = fx_halftone(px, TIME, uv);
	COLOR = col;
}
