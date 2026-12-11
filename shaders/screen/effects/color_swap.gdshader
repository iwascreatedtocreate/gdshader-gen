// color_swap · made with gdshader.iwascreatedtocreate.com · godot 4.x
// full screen effect: CanvasLayer > ColorRect (anchors Full Rect, mouse filter Ignore) > Material > New ShaderMaterial
// effects: color swap

shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;

// works best on pixel art with flat colors. raise tolerance for anti-aliased art.
group_uniforms swap;
uniform vec4 swap_from1 : source_color = vec4(0.36, 0.8, 0.35, 1.0);
uniform vec4 swap_to1 : source_color = vec4(0.9, 0.35, 0.3, 1.0);
uniform float swap_tolerance : hint_range(0.0, 1.0, 0.005) = 0.1;
uniform float swap_smoothness : hint_range(0.0, 0.5, 0.005) = 0.05;
group_uniforms;

void fragment() {
	vec2 uv = SCREEN_UV;
	vec4 col = textureLod(screen_texture, uv, 0.0);
	// color swap
	{
		vec3 src = col.rgb;
		col.rgb = mix(col.rgb, swap_to1.rgb, (1.0 - smoothstep(swap_tolerance, swap_tolerance + swap_smoothness + 0.0001, distance(src, swap_from1.rgb))) * swap_to1.a);
	}
	COLOR = col;
}
