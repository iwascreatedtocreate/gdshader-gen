// 1_bit_threshold · made with gdshader.iwascreatedtocreate.com · godot 4.x
// full screen effect: CanvasLayer > ColorRect (anchors Full Rect, mouse filter Ignore) > Material > New ShaderMaterial
// effects: 1-bit threshold

shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;

group_uniforms threshold;
uniform float threshold_threshold : hint_range(0.0, 1.0, 0.01) = 0.5;
uniform float threshold_softness : hint_range(0.0, 0.5, 0.01) = 0.02;
uniform vec4 threshold_dark : source_color = vec4(0.07, 0.06, 0.1, 1.0);
uniform vec4 threshold_light : source_color = vec4(0.95, 0.93, 0.86, 1.0);
group_uniforms;

float luma(vec3 c) {
	return dot(c, vec3(0.299, 0.587, 0.114));
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec4 col = textureLod(screen_texture, uv, 0.0);
	// 1-bit threshold
	{
		float k = smoothstep(threshold_threshold - threshold_softness, threshold_threshold + threshold_softness + 0.0001, luma(col.rgb));
		col.rgb = mix(threshold_dark.rgb, threshold_light.rgb, k);
	}
	COLOR = col;
}
