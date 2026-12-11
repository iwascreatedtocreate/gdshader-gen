// ascii · made with gdshader.iwascreatedtocreate.com · godot 4.x
// full screen effect: CanvasLayer > ColorRect (anchors Full Rect, mouse filter Ignore) > Material > New ShaderMaterial
// effects: ascii

shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;

group_uniforms ascii;
uniform float ascii_cell : hint_range(6.0, 32.0, 1.0) = 10.0;
uniform vec4 ascii_ink : source_color = vec4(0.35, 1.0, 0.55, 1.0);
uniform vec4 ascii_bg : source_color = vec4(0.02, 0.04, 0.03, 1.0);
uniform float ascii_gain : hint_range(0.2, 3.0, 0.05) = 1.2;
group_uniforms;

float luma(vec3 c) {
	return dot(c, vec3(0.299, 0.587, 0.114));
}

vec4 src_sample(vec2 px, float t, vec2 p) {
	return textureLod(screen_texture, p, 0.0);
}

// ascii
vec4 fx_ascii(vec2 px, float t, vec2 p) {
	vec2 q = p / px / ascii_cell;
	vec2 cc = (floor(q) + 0.5) * ascii_cell * px;
	vec4 c = src_sample(px, t, cc);
	float l = clamp(luma(c.rgb) * ascii_gain, 0.0, 0.999);
	int glyph = l < 0.100 ? 0 : l < 0.200 ? 4194304 : l < 0.300 ? 131200 : l < 0.400 ? 14336 : l < 0.500 ? 459200 : l < 0.600 ? 145536 : l < 0.700 ? 22511061 : l < 0.800 ? 27070835 : l < 0.900 ? 11512810 : 31520430;
	vec2 f = fract(q) * 6.0;
	ivec2 b = ivec2(floor(f));
	int bit = 0;
	if (b.x < 5 && b.y < 5) {
		bit = (glyph >> (b.x + b.y * 5)) & 1;
	}
	return vec4(mix(ascii_bg.rgb, ascii_ink.rgb, float(bit)), 1.0);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 px = SCREEN_PIXEL_SIZE;
	vec4 col = fx_ascii(px, TIME, uv);
	COLOR = col;
}
