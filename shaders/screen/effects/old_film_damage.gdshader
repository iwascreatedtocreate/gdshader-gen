// old_film_damage · made with gdshader.iwascreatedtocreate.com · godot 4.x
// full screen effect: CanvasLayer > ColorRect (anchors Full Rect, mouse filter Ignore) > Material > New ShaderMaterial
// effects: old film damage

shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;

group_uniforms oldfilm;
uniform float oldfilm_flicker : hint_range(0.0, 0.6, 0.01) = 0.15;
uniform float oldfilm_scratches : hint_range(0.0, 1.0, 0.01) = 0.4;
uniform float oldfilm_dust : hint_range(0.0, 1.0, 0.01) = 0.4;
group_uniforms;

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 px = SCREEN_PIXEL_SIZE;
	vec4 col = textureLod(screen_texture, uv, 0.0);
	// old film damage
	{
		float tt = floor(TIME * 18.0);
		col.rgb *= 1.0 + (hash12(vec2(tt, 2.0)) - 0.5) * oldfilm_flicker;
		for (int i = 0; i < 3; i++) {
			float fi = float(i);
			float x = hash12(vec2(tt, fi * 13.0));
			float on = step(1.0 - oldfilm_scratches * 0.6, hash12(vec2(tt, fi * 7.0 + 1.0)));
			float line = 1.0 - smoothstep(0.0, 1.5 * px.x, abs(uv.x - x));
			col.rgb = mix(col.rgb, vec3(0.92), line * on * 0.5);
		}
		float dust = step(1.0 - oldfilm_dust * 0.004, hash12(floor(uv / px / 3.0) + tt * 3.7));
		col.rgb = mix(col.rgb, vec3(0.06), dust);
	}
	COLOR = col;
}
