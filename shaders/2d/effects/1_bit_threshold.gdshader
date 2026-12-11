// 1_bit_threshold · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a Sprite2D, AnimatedSprite2D, TextureRect or any CanvasItem: Material > New ShaderMaterial > Shader > Load
// effects: 1-bit threshold

shader_type canvas_item;

group_uniforms threshold;
uniform float threshold_threshold : hint_range(0.0, 1.0, 0.01) = 0.5;
uniform float threshold_softness : hint_range(0.0, 0.5, 0.01) = 0.02;
uniform vec4 threshold_dark : source_color = vec4(0.07, 0.06, 0.1, 1.0);
uniform vec4 threshold_light : source_color = vec4(0.95, 0.93, 0.86, 1.0);
group_uniforms;

varying vec4 vmodulate;

float luma(vec3 c) {
	return dot(c, vec3(0.299, 0.587, 0.114));
}

void vertex() {
	// keep the node's modulate, writing COLOR in fragment() would drop it
	vmodulate = COLOR;
}

void fragment() {
	vec2 uv = UV;
	vec4 col = texture(TEXTURE, uv);
	// 1-bit threshold
	{
		float k = smoothstep(threshold_threshold - threshold_softness, threshold_threshold + threshold_softness + 0.0001, luma(col.rgb));
		col.rgb = mix(threshold_dark.rgb, threshold_light.rgb, k);
	}
	COLOR = col * vmodulate;
}
