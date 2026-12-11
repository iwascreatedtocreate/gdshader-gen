// brightness_contrast_saturation · made with gdshader.iwascreatedtocreate.com · godot 4.x
// full screen effect: CanvasLayer > ColorRect (anchors Full Rect, mouse filter Ignore) > Material > New ShaderMaterial
// effects: brightness / contrast / saturation

shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;

group_uniforms adjust;
uniform float adjust_brightness : hint_range(-1.0, 1.0, 0.01) = 0.0;
uniform float adjust_contrast : hint_range(0.0, 3.0, 0.01) = 1.0;
uniform float adjust_saturation : hint_range(0.0, 3.0, 0.01) = 1.0;
uniform float adjust_exposure : hint_range(-3.0, 3.0, 0.05) = 0.0;
uniform float adjust_gamma : hint_range(0.2, 3.0, 0.01) = 1.0;
group_uniforms;

float luma(vec3 c) {
	return dot(c, vec3(0.299, 0.587, 0.114));
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec4 col = textureLod(screen_texture, uv, 0.0);
	// brightness / contrast / saturation
	{
		col.rgb *= exp2(adjust_exposure);
		col.rgb += adjust_brightness;
		col.rgb = (col.rgb - 0.5) * adjust_contrast + 0.5;
		col.rgb = mix(vec3(luma(col.rgb)), col.rgb, adjust_saturation);
		col.rgb = pow(max(col.rgb, vec3(0.0)), vec3(1.0 / adjust_gamma));
	}
	COLOR = col;
}
