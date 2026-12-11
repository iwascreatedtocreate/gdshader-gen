// palette_swap · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a Sprite2D, AnimatedSprite2D, TextureRect or any CanvasItem: Material > New ShaderMaterial > Shader > Load
// effects: color swap

shader_type canvas_item;

// works best on pixel art with flat colors. raise tolerance for anti-aliased art.
group_uniforms swap;
uniform vec4 swap_from1 : source_color = vec4(0.36, 0.8, 0.35, 1.0);
uniform vec4 swap_to1 : source_color = vec4(0.95, 0.45, 0.25, 1.0);
uniform vec4 swap_from2 : source_color = vec4(0.2, 0.55, 0.25, 1.0);
uniform vec4 swap_to2 : source_color = vec4(0.65, 0.2, 0.15, 1.0);
uniform float swap_tolerance : hint_range(0.0, 1.0, 0.005) = 0.08;
uniform float swap_smoothness : hint_range(0.0, 0.5, 0.005) = 0.05;
group_uniforms;

varying vec4 vmodulate;

void vertex() {
	// keep the node's modulate, writing COLOR in fragment() would drop it
	vmodulate = COLOR;
}

void fragment() {
	vec2 uv = UV;
	vec4 col = texture(TEXTURE, uv);
	// color swap
	{
		vec3 src = col.rgb;
		col.rgb = mix(col.rgb, swap_to1.rgb, (1.0 - smoothstep(swap_tolerance, swap_tolerance + swap_smoothness + 0.0001, distance(src, swap_from1.rgb))) * swap_to1.a);
		col.rgb = mix(col.rgb, swap_to2.rgb, (1.0 - smoothstep(swap_tolerance, swap_tolerance + swap_smoothness + 0.0001, distance(src, swap_from2.rgb))) * swap_to2.a);
	}
	COLOR = col * vmodulate;
}
