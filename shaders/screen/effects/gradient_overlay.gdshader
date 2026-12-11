// gradient_overlay · made with gdshader.iwascreatedtocreate.com · godot 4.x
// full screen effect: CanvasLayer > ColorRect (anchors Full Rect, mouse filter Ignore) > Material > New ShaderMaterial
// effects: gradient overlay

shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;

group_uniforms gradient;
uniform vec4 gradient_a : source_color = vec4(1.0, 0.85, 0.3, 1.0);
uniform vec4 gradient_b : source_color = vec4(0.1, 0.55, 1.0, 1.0);
uniform float gradient_angle : hint_range(-180.0, 180.0, 1.0) = 90.0;
uniform float gradient_amount : hint_range(0.0, 1.0, 0.01) = 0.5;
group_uniforms;

vec2 rotate2d(vec2 p, float a) {
	float s = sin(a);
	float c = cos(a);
	return vec2(c * p.x - s * p.y, s * p.x + c * p.y);
}

vec3 blend_overlay(vec3 base, vec3 b) {
	return mix(2.0 * base * b, 1.0 - 2.0 * (1.0 - base) * (1.0 - b), step(0.5, base));
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 buv = uv;
	vec4 col = textureLod(screen_texture, uv, 0.0);
	// gradient overlay
	{
		vec2 d = rotate2d(buv - 0.5, -radians(gradient_angle));
		vec4 g = mix(gradient_a, gradient_b, clamp(d.x + 0.5, 0.0, 1.0));
		col.rgb = mix(col.rgb, blend_overlay(col.rgb, g.rgb), gradient_amount * g.a);
	}
	COLOR = col;
}
