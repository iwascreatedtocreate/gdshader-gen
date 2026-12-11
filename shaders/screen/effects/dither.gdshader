// dither · made with gdshader.iwascreatedtocreate.com · godot 4.x
// full screen effect: CanvasLayer > ColorRect (anchors Full Rect, mouse filter Ignore) > Material > New ShaderMaterial
// effects: dither

shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;

group_uniforms dither;
uniform float dither_levels : hint_range(2.0, 16.0, 1.0) = 4.0;
uniform float dither_scale : hint_range(1.0, 8.0, 1.0) = 1.0;
uniform float dither_strength : hint_range(0.0, 1.0, 0.01) = 1.0;
group_uniforms;

float bayer2(vec2 a) {
	a = floor(a);
	return fract(a.x / 2.0 + a.y * a.y * 0.75);
}

float bayer4(vec2 a) {
	return bayer2(0.5 * a) * 0.25 + bayer2(a);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 px = SCREEN_PIXEL_SIZE;
	vec4 col = textureLod(screen_texture, uv, 0.0);
	// dither
	{
		float lv = max(dither_levels - 1.0, 1.0);
		float bd = (bayer4(floor((uv / px) / dither_scale)) - 0.5) * dither_strength;
		col.rgb = clamp(floor(col.rgb * lv + 0.5 + bd) / lv, 0.0, 1.0);
	}
	COLOR = col;
}
