// sharpen · made with gdshader.iwascreatedtocreate.com · godot 4.x
// full screen effect: CanvasLayer > ColorRect (anchors Full Rect, mouse filter Ignore) > Material > New ShaderMaterial
// effects: sharpen

shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;

group_uniforms sharpen;
uniform float sharpen_amount : hint_range(0.0, 3.0, 0.05) = 0.8;
uniform float sharpen_radius : hint_range(0.5, 3.0, 0.1) = 1.0;
group_uniforms;

vec4 src_sample(vec2 px, float t, vec2 p) {
	return textureLod(screen_texture, p, 0.0);
}

// sharpen
vec4 fx_sharpen(vec2 px, float t, vec2 p) {
	vec4 c = src_sample(px, t, p);
	vec2 o = px * sharpen_radius;
	vec3 n = src_sample(px, t, p + vec2(o.x, 0.0)).rgb + src_sample(px, t, p - vec2(o.x, 0.0)).rgb + src_sample(px, t, p + vec2(0.0, o.y)).rgb + src_sample(px, t, p - vec2(0.0, o.y)).rgb;
	return vec4(clamp(c.rgb + (c.rgb * 4.0 - n) * sharpen_amount, 0.0, 1.0), c.a);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 px = SCREEN_PIXEL_SIZE;
	vec4 col = fx_sharpen(px, TIME, uv);
	COLOR = col;
}
