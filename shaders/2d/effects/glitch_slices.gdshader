// glitch_slices · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a Sprite2D, AnimatedSprite2D, TextureRect or any CanvasItem: Material > New ShaderMaterial > Shader > Load
// effects: glitch slices

shader_type canvas_item;

// drive glitch_intensity from code (0 = calm) to glitch only when something happens.
group_uniforms glitch;
uniform float glitch_intensity : hint_range(0.0, 1.0, 0.01) = 1.0;
uniform float glitch_strength : hint_range(0.0, 64.0, 0.5) = 12.0;
uniform float glitch_slices : hint_range(2.0, 120.0, 1.0) = 28.0;
uniform float glitch_speed : hint_range(1.0, 30.0, 0.5) = 8.0;
uniform float glitch_chance : hint_range(0.0, 1.0, 0.01) = 0.25;
group_uniforms;

varying vec4 vmodulate;

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

void vertex() {
	// keep the node's modulate, writing COLOR in fragment() would drop it
	vmodulate = COLOR;
}

void fragment() {
	vec2 uv = UV;
	vec2 px = TEXTURE_PIXEL_SIZE;
	// glitch slices
	{
		float tt = floor(TIME * glitch_speed);
		float row = floor(uv.y * glitch_slices);
		float on = step(1.0 - glitch_chance, hash12(vec2(row, tt)));
		uv.x += (hash12(vec2(row * 1.7, tt + 3.1)) * 2.0 - 1.0) * on * glitch_strength * px.x * glitch_intensity;
	}
	vec4 col = texture(TEXTURE, uv);
	COLOR = col * vmodulate;
}
