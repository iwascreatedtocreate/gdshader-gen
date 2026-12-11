// crt_curve · made with gdshader.iwascreatedtocreate.com · godot 4.x
// full screen effect: CanvasLayer > ColorRect (anchors Full Rect, mouse filter Ignore) > Material > New ShaderMaterial
// effects: crt curve

shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;

group_uniforms crt;
uniform float crt_curvature : hint_range(0.0, 1.0, 0.01) = 0.3;
uniform float crt_corner : hint_range(0.0, 0.2, 0.005) = 0.04;
uniform vec4 crt_border : source_color = vec4(0.0, 0.0, 0.0, 1.0);
group_uniforms;

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 px = SCREEN_PIXEL_SIZE;
	// crt curve
	{
		vec2 d = uv * 2.0 - 1.0;
		d *= 1.0 + crt_curvature * 0.25 * (d.yx * d.yx);
		uv = d * 0.5 + 0.5;
	}
	vec4 col = textureLod(screen_texture, uv, 0.0);
	// crt curve
	{
		vec2 e = abs(uv - 0.5) - (0.5 - crt_corner);
		float dist = length(max(e, 0.0)) + min(max(e.x, e.y), 0.0) - crt_corner;
		float inside = 1.0 - smoothstep(-max(px.x, px.y) * 1.5, 0.0, dist);
		col.rgb = mix(crt_border.rgb, col.rgb, inside);
	}
	COLOR = col;
}
