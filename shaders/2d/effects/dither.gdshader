// dither · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a Sprite2D, AnimatedSprite2D, TextureRect or any CanvasItem: Material > New ShaderMaterial > Shader > Load
// effects: dither

shader_type canvas_item;

group_uniforms dither;
uniform float dither_levels : hint_range(2.0, 16.0, 1.0) = 4.0;
uniform float dither_scale : hint_range(1.0, 8.0, 1.0) = 1.0;
uniform float dither_strength : hint_range(0.0, 1.0, 0.01) = 1.0;
group_uniforms;

varying vec4 vmodulate;

float bayer2(vec2 a) {
	a = floor(a);
	return fract(a.x / 2.0 + a.y * a.y * 0.75);
}

float bayer4(vec2 a) {
	return bayer2(0.5 * a) * 0.25 + bayer2(a);
}

void vertex() {
	// keep the node's modulate, writing COLOR in fragment() would drop it
	vmodulate = COLOR;
}

void fragment() {
	vec2 uv = UV;
	vec2 px = TEXTURE_PIXEL_SIZE;
	vec4 col = texture(TEXTURE, uv);
	// dither
	{
		float lv = max(dither_levels - 1.0, 1.0);
		float bd = (bayer4(floor((uv / px) / dither_scale)) - 0.5) * dither_strength;
		col.rgb = clamp(floor(col.rgb * lv + 0.5 + bd) / lv, 0.0, 1.0);
	}
	COLOR = col * vmodulate;
}
