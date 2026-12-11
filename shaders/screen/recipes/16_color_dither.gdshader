// 16_color_dither · made with gdshader.iwascreatedtocreate.com · godot 4.x
// full screen effect: CanvasLayer > ColorRect (anchors Full Rect, mouse filter Ignore) > Material > New ShaderMaterial
// effects: pixelate, retro palette

shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;

group_uniforms pixelate;
uniform float pixelate_size : hint_range(1.0, 64.0, 1.0) = 2.0;
group_uniforms;

group_uniforms palette;
uniform float palette_dither : hint_range(0.0, 1.0, 0.01) = 0.45;
uniform float palette_dither_scale : hint_range(1.0, 8.0, 1.0) = 2.0;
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
	// pixelate
	{
		vec2 cell = px * max(pixelate_size, 1.0);
		uv = (floor(uv / cell) + 0.5) * cell;
	}
	vec4 col = textureLod(screen_texture, uv, 0.0);
	// retro palette
	{
		vec3 pal[16] = vec3[16](vec3(0.000, 0.000, 0.000), vec3(0.114, 0.169, 0.325), vec3(0.494, 0.145, 0.325), vec3(0.000, 0.529, 0.318), vec3(0.671, 0.322, 0.212), vec3(0.373, 0.341, 0.310), vec3(0.761, 0.765, 0.780), vec3(1.000, 0.945, 0.910), vec3(1.000, 0.000, 0.302), vec3(1.000, 0.639, 0.000), vec3(1.000, 0.925, 0.153), vec3(0.000, 0.894, 0.212), vec3(0.161, 0.678, 1.000), vec3(0.514, 0.463, 0.612), vec3(1.000, 0.467, 0.659), vec3(1.000, 0.800, 0.667));
		vec3 c = col.rgb + (bayer4(floor((uv / px) / palette_dither_scale)) - 0.5) * palette_dither * 0.35;
		vec3 best = pal[0];
		float bd = 1e9;
		for (int i = 0; i < 16; i++) {
			vec3 dd = c - pal[i];
			float dist = dot(dd, dd);
			if (dist < bd) {
				bd = dist;
				best = pal[i];
			}
		}
		col.rgb = best;
	}
	COLOR = col;
}
