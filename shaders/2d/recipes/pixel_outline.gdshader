// pixel_outline · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a Sprite2D, AnimatedSprite2D, TextureRect or any CanvasItem: Material > New ShaderMaterial > Shader > Load
// effects: outline

shader_type canvas_item;

// needs padding (settings) at least as big as the width, or the line gets cut at the sprite edge.
group_uniforms outline;
uniform vec4 outline_color : source_color = vec4(0.05, 0.04, 0.09, 1.0);
uniform float outline_width : hint_range(0.0, 16.0, 0.5) = 1.0;
/** Fades the line in and out, 0 = steady */
uniform float outline_pulse : hint_range(0.0, 10.0, 0.1) = 0.0;
group_uniforms;

varying vec4 vmodulate;

vec4 alpha_over(vec4 a, vec4 b) {
	float o = a.a + b.a * (1.0 - a.a);
	vec3 c = a.rgb * a.a + b.rgb * b.a * (1.0 - a.a);
	return vec4(o > 0.0 ? c / o : vec3(0.0), o);
}

vec4 src_sample(sampler2D tex, vec2 px, float t, vec2 p) {
	vec4 c = texture(tex, p);
	// outside the real texture is empty (the quad got bigger in vertex)
	c *= step(0.0, p.x) * step(p.x, 1.0) * step(0.0, p.y) * step(p.y, 1.0);
	return c;
}

void vertex() {
	// grow the quad so effects can draw outside the sprite
	vec2 tex_size = 1.0 / TEXTURE_PIXEL_SIZE;
	VERTEX += (UV * 2.0 - 1.0) * 2.0;
	UV = (UV - 0.5) * (tex_size + 4.0) / tex_size + 0.5;
	// keep the node's modulate, writing COLOR in fragment() would drop it
	vmodulate = COLOR;
}

void fragment() {
	vec2 uv = UV;
	vec2 px = TEXTURE_PIXEL_SIZE;
	vec4 col = src_sample(TEXTURE, px, TIME, uv);
	// outline
	{
		float outer = 0.0;
		float inner = 1.0;
		for (int i = 0; i < 4; i++) {
			float a = TAU * float(i) / 4.0;
			vec2 o = round(vec2(cos(a), sin(a))) * outline_width * px;
			float a1 = src_sample(TEXTURE, px, TIME, uv + o).a;
			float a2 = src_sample(TEXTURE, px, TIME, uv + o * 0.5).a;
			outer = max(outer, max(a1, a2));
			inner = min(inner, min(a1, a2));
		}
		float pulse = outline_pulse > 0.0 ? 0.6 + 0.4 * sin(TIME * outline_pulse) : 1.0;
		col = alpha_over(col, vec4(outline_color.rgb, outline_color.a * outer * pulse));
	}
	COLOR = col * vmodulate;
}
