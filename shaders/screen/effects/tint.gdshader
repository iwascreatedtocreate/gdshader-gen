// tint · made with gdshader.iwascreatedtocreate.com · godot 4.x
// full screen effect: CanvasLayer > ColorRect (anchors Full Rect, mouse filter Ignore) > Material > New ShaderMaterial
// effects: tint

shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;

group_uniforms tint;
uniform vec4 tint_color : source_color = vec4(1.0, 0.55, 0.2, 1.0);
uniform float tint_amount : hint_range(0.0, 1.0, 0.01) = 0.5;
group_uniforms;

float luma(vec3 c) {
	return dot(c, vec3(0.299, 0.587, 0.114));
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec4 col = textureLod(screen_texture, uv, 0.0);
	// tint
	{
		col.rgb = mix(col.rgb, clamp(tint_color.rgb * (luma(col.rgb) / max(luma(tint_color.rgb), 0.001)), 0.0, 1.0), tint_amount * tint_color.a);
	}
	COLOR = col;
}
