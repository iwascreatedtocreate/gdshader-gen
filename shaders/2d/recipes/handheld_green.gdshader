// handheld_green · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a Sprite2D, AnimatedSprite2D, TextureRect or any CanvasItem: Material > New ShaderMaterial > Shader > Load
// effects: retro palette

shader_type canvas_item;

group_uniforms palette;
uniform float palette_dither : hint_range(0.0, 1.0, 0.01) = 0.3;
uniform float palette_dither_scale : hint_range(1.0, 8.0, 1.0) = 1.0;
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
	COLOR = col * vmodulate;
}
