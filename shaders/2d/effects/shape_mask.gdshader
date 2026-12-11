// shape_mask · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a Sprite2D, AnimatedSprite2D, TextureRect or any CanvasItem: Material > New ShaderMaterial > Shader > Load
// effects: shape mask

shader_type canvas_item;

group_uniforms shape;
uniform float shape_radius : hint_range(0.0, 128.0, 0.5) = 16.0;
uniform float shape_border : hint_range(0.0, 16.0, 0.25) = 3.0;
uniform vec4 shape_border_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float shape_softness : hint_range(0.25, 4.0, 0.05) = 1.0;
group_uniforms;

varying vec4 vmodulate;

void vertex() {
	// keep the node's modulate, writing COLOR in fragment() would drop it
	vmodulate = COLOR;
}

void fragment() {
	vec2 uv = UV;
	vec2 px = TEXTURE_PIXEL_SIZE;
	vec4 col = texture(TEXTURE, uv);
	// shape mask
	{
		vec2 sz = 1.0 / px;
		vec2 q = (uv - 0.5) * sz;
		vec2 e = abs(q) - (sz * 0.5 - shape_radius);
		float d = length(max(e, 0.0)) + min(max(e.x, e.y), 0.0) - shape_radius;
		float aa = shape_softness * 0.5;
		float inside = 1.0 - smoothstep(-aa, aa, d);
		float core = 1.0 - smoothstep(-aa, aa, d + shape_border);
		col.rgb = mix(col.rgb, shape_border_color.rgb, (inside - core) * shape_border_color.a);
		col.a = mix(col.a, max(col.a, shape_border_color.a), inside - core);
		col.a *= inside;
	}
	COLOR = col * vmodulate;
}
