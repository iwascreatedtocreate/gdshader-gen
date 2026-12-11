// round_avatar · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a Sprite2D, AnimatedSprite2D, TextureRect or any CanvasItem: Material > New ShaderMaterial > Shader > Load
// effects: drop shadow, shape mask

shader_type canvas_item;

group_uniforms shadow;
uniform vec2 shadow_offset = vec2(0.0, 4.0);
uniform vec4 shadow_color : source_color = vec4(0.0, 0.0, 0.0, 0.45);
uniform float shadow_softness : hint_range(0.0, 16.0, 0.25) = 3.0;
group_uniforms;

group_uniforms shape;
uniform float shape_border : hint_range(0.0, 16.0, 0.25) = 4.0;
uniform vec4 shape_border_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float shape_softness : hint_range(0.25, 4.0, 0.05) = 1.0;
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
	VERTEX += (UV * 2.0 - 1.0) * 10.0;
	UV = (UV - 0.5) * (tex_size + 20.0) / tex_size + 0.5;
	// keep the node's modulate, writing COLOR in fragment() would drop it
	vmodulate = COLOR;
}

void fragment() {
	vec2 uv = UV;
	vec2 px = TEXTURE_PIXEL_SIZE;
	vec4 col = src_sample(TEXTURE, px, TIME, uv);
	// drop shadow
	{
		vec2 sp = uv - shadow_offset * px;
		float sa = 0.0;
		for (int x = -1; x <= 1; x++) {
			for (int y = -1; y <= 1; y++) {
				sa += src_sample(TEXTURE, px, TIME, sp + vec2(float(x), float(y)) * shadow_softness * px).a;
			}
		}
		col = alpha_over(col, vec4(shadow_color.rgb, shadow_color.a * sa / 9.0));
	}
	// shape mask
	{
		vec2 sz = 1.0 / px;
		vec2 q = (uv - 0.5) * sz;
		float d = length(q) - min(sz.x, sz.y) * 0.5;
		float aa = shape_softness * 0.5;
		float inside = 1.0 - smoothstep(-aa, aa, d);
		float core = 1.0 - smoothstep(-aa, aa, d + shape_border);
		col.rgb = mix(col.rgb, shape_border_color.rgb, (inside - core) * shape_border_color.a);
		col.a = mix(col.a, max(col.a, shape_border_color.a), inside - core);
		col.a *= inside;
	}
	COLOR = col * vmodulate;
}
