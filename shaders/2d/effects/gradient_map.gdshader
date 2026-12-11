// gradient_map · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a Sprite2D, AnimatedSprite2D, TextureRect or any CanvasItem: Material > New ShaderMaterial > Shader > Load
// effects: gradient map

shader_type canvas_item;

group_uniforms gradmap;
uniform vec4 gradmap_c1 : source_color = vec4(0.05, 0.07, 0.2, 1.0);
uniform vec4 gradmap_c2 : source_color = vec4(0.05, 0.6, 0.62, 1.0);
uniform vec4 gradmap_c3 : source_color = vec4(1.0, 0.92, 0.55, 1.0);
uniform float gradmap_amount : hint_range(0.0, 1.0, 0.01) = 1.0;
/** Scrolls the gradient, nice for lava and energy */
uniform float gradmap_cycle : hint_range(-2.0, 2.0, 0.01) = 0.0;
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
	// gradient map
	{
		float l = clamp(luma(col.rgb), 0.0, 1.0);
		l = gradmap_cycle != 0.0 ? fract(l + TIME * gradmap_cycle) : l;
		float seg = l * 2.0;
		vec3 g = gradmap_c1.rgb;
		g = mix(g, gradmap_c2.rgb, clamp(seg - 0.0, 0.0, 1.0));
		g = mix(g, gradmap_c3.rgb, clamp(seg - 1.0, 0.0, 1.0));
		col.rgb = mix(col.rgb, g, gradmap_amount);
	}
	COLOR = col * vmodulate;
}
