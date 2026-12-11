// speed_lines · made with gdshader.iwascreatedtocreate.com · godot 4.x
// full screen effect: CanvasLayer > ColorRect (anchors Full Rect, mouse filter Ignore) > Material > New ShaderMaterial
// effects: speed lines

shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;

// drive speedlines_amount from code (0..1) with the player speed.
group_uniforms speedlines;
uniform float speedlines_amount : hint_range(0.0, 1.0, 0.01) = 1.0;
uniform vec4 speedlines_color : source_color = vec4(1.0, 1.0, 1.0, 0.85);
uniform float speedlines_density : hint_range(20.0, 300.0, 1.0) = 120.0;
uniform float speedlines_thickness : hint_range(0.0, 1.0, 0.01) = 0.3;
uniform float speedlines_inner : hint_range(0.0, 1.0, 0.01) = 0.35;
uniform float speedlines_softness : hint_range(0.0, 0.5, 0.01) = 0.2;
uniform float speedlines_speed : hint_range(1.0, 30.0, 0.5) = 14.0;
uniform vec2 speedlines_center = vec2(0.5, 0.5);
group_uniforms;

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 buv = uv;
	vec2 px = SCREEN_PIXEL_SIZE;
	float aspect = px.y / px.x;
	vec4 col = textureLod(screen_texture, uv, 0.0);
	// speed lines
	{
		vec2 d = buv - speedlines_center;
		d.x *= aspect;
		float seg = floor((atan(d.y, d.x) / TAU + 0.5) * speedlines_density);
		float tt = floor(TIME * speedlines_speed);
		float line = step(1.0 - speedlines_thickness, hash12(vec2(seg, tt)));
		float m = smoothstep(speedlines_inner, speedlines_inner + speedlines_softness + 0.0001, length(d) * (0.8 + 0.4 * hash12(vec2(seg, tt + 7.0))));
		col.rgb = mix(col.rgb, speedlines_color.rgb, line * m * speedlines_amount * speedlines_color.a);
	}
	COLOR = col;
}
