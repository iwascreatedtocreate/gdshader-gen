// zoom_blur · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a Sprite2D, AnimatedSprite2D, TextureRect or any CanvasItem: Material > New ShaderMaterial > Shader > Load
// effects: zoom blur

shader_type canvas_item;

// drive zoomblur_strength from code to kick it in for a moment.
group_uniforms zoomblur;
uniform vec2 zoomblur_center = vec2(0.5, 0.5);
uniform float zoomblur_strength : hint_range(0.0, 0.5, 0.005) = 0.08;
group_uniforms;

varying vec4 vmodulate;

vec4 src_sample(sampler2D tex, vec2 px, float t, vec2 p) {
	vec4 c = texture(tex, p);
	return c;
}

// zoom blur
vec4 fx_zoomblur(sampler2D tex, vec2 px, float t, vec2 p) {
	vec2 d = p - zoomblur_center;
	vec4 acc = vec4(0.0);
	for (int i = 0; i < 16; i++) {
		acc += src_sample(tex, px, t, p - d * zoomblur_strength * (float(i) / 16.0));
	}
	return acc / 16.0;
}

void vertex() {
	// keep the node's modulate, writing COLOR in fragment() would drop it
	vmodulate = COLOR;
}

void fragment() {
	vec2 uv = UV;
	vec2 px = TEXTURE_PIXEL_SIZE;
	vec4 col = fx_zoomblur(TEXTURE, px, TIME, uv);
	COLOR = col * vmodulate;
}
