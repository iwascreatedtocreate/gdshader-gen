// split_toning · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a Sprite2D, AnimatedSprite2D, TextureRect or any CanvasItem: Material > New ShaderMaterial > Shader > Load
// effects: split toning

shader_type canvas_item;

group_uniforms splittone;
uniform vec4 splittone_shadows : source_color = vec4(0.1, 0.35, 0.55, 1.0);
uniform vec4 splittone_highlights : source_color = vec4(1.0, 0.72, 0.4, 1.0);
uniform float splittone_balance : hint_range(-1.0, 1.0, 0.01) = 0.0;
uniform float splittone_amount : hint_range(0.0, 1.0, 0.01) = 0.5;
group_uniforms;

varying vec4 vmodulate;

float luma(vec3 c) {
	return dot(c, vec3(0.299, 0.587, 0.114));
}

vec3 blend_soft_light(vec3 base, vec3 b) {
	return mix(2.0 * base * b + base * base * (1.0 - 2.0 * b), sqrt(max(base, vec3(0.0))) * (2.0 * b - 1.0) + 2.0 * base * (1.0 - b), step(0.5, b));
}

void vertex() {
	// keep the node's modulate, writing COLOR in fragment() would drop it
	vmodulate = COLOR;
}

void fragment() {
	vec2 uv = UV;
	vec4 col = texture(TEXTURE, uv);
	// split toning
	{
		float k = smoothstep(0.0, 1.0, clamp(luma(col.rgb) + splittone_balance * 0.5, 0.0, 1.0));
		vec3 tone = mix(splittone_shadows.rgb, splittone_highlights.rgb, k);
		col.rgb = mix(col.rgb, blend_soft_light(col.rgb, tone), splittone_amount);
	}
	COLOR = col * vmodulate;
}
