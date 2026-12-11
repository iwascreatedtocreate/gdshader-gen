// zoom_blur · made with gdshader.iwascreatedtocreate.com · godot 4.x
// full screen effect: CanvasLayer > ColorRect (anchors Full Rect, mouse filter Ignore) > Material > New ShaderMaterial
// effects: zoom blur

shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;

// drive zoomblur_strength from code to kick it in for a moment.
group_uniforms zoomblur;
uniform vec2 zoomblur_center = vec2(0.5, 0.5);
uniform float zoomblur_strength : hint_range(0.0, 0.5, 0.005) = 0.08;
group_uniforms;

vec4 src_sample(vec2 px, float t, vec2 p) {
	return textureLod(screen_texture, p, 0.0);
}

// zoom blur
vec4 fx_zoomblur(vec2 px, float t, vec2 p) {
	vec2 d = p - zoomblur_center;
	vec4 acc = vec4(0.0);
	for (int i = 0; i < 16; i++) {
		acc += src_sample(px, t, p - d * zoomblur_strength * (float(i) / 16.0));
	}
	return acc / 16.0;
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 px = SCREEN_PIXEL_SIZE;
	vec4 col = fx_zoomblur(px, TIME, uv);
	COLOR = col;
}
