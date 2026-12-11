// grayscale · made with gdshader.iwascreatedtocreate.com · godot 4.x
// full screen effect: CanvasLayer > ColorRect (anchors Full Rect, mouse filter Ignore) > Material > New ShaderMaterial
// effects: grayscale

shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;

group_uniforms grayscale;
uniform float grayscale_amount : hint_range(0.0, 1.0, 0.01) = 1.0;
group_uniforms;

float luma(vec3 c) {
	return dot(c, vec3(0.299, 0.587, 0.114));
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec4 col = textureLod(screen_texture, uv, 0.0);
	// grayscale
	{
		col.rgb = mix(col.rgb, vec3(luma(col.rgb)), grayscale_amount);
	}
	COLOR = col;
}
