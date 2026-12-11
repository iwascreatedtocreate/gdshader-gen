// film_grain · made with gdshader.iwascreatedtocreate.com · godot 4.x
// full screen effect: CanvasLayer > ColorRect (anchors Full Rect, mouse filter Ignore) > Material > New ShaderMaterial
// effects: film grain

shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;

group_uniforms grain;
uniform float grain_amount : hint_range(0.0, 0.6, 0.005) = 0.1;
uniform float grain_size : hint_range(1.0, 8.0, 0.5) = 1.0;
/** 0 = static noise */
uniform float grain_fps : hint_range(0.0, 60.0, 1.0) = 24.0;
uniform bool grain_colored = false;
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
	// film grain
	{
		vec2 g = floor((uv / px) / grain_size);
		float tt = floor(TIME * grain_fps);
		vec3 n = grain_colored ? vec3(hash12(g + tt * 17.31), hash12(g + tt * 17.31 + 3.7), hash12(g + tt * 17.31 + 7.9)) : vec3(hash12(g + tt * 17.31));
		col.rgb += (n - 0.5) * grain_amount;
	}
	COLOR = col;
}
