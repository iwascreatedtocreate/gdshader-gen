// handheld_4_color · made with gdshader.iwascreatedtocreate.com · godot 4.x
// full screen effect: CanvasLayer > ColorRect (anchors Full Rect, mouse filter Ignore) > Material > New ShaderMaterial
// effects: pixelate, retro palette

shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;

group_uniforms pixelate;
uniform float pixelate_size : hint_range(1.0, 64.0, 1.0) = 3.0;
group_uniforms;

group_uniforms palette;
uniform float palette_dither : hint_range(0.0, 1.0, 0.01) = 0.35;
uniform float palette_dither_scale : hint_range(1.0, 8.0, 1.0) = 3.0;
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
		vec3 pal[4] = vec3[4](vec3(0.059, 0.220, 0.059), vec3(0.188, 0.384, 0.188), vec3(0.545, 0.675, 0.059), vec3(0.608, 0.737, 0.059));
		vec3 c = col.rgb + (bayer4(floor((uv / px) / palette_dither_scale)) - 0.5) * palette_dither * 0.35;
		vec3 best = pal[0];
		float bd = 1e9;
		for (int i = 0; i < 4; i++) {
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
