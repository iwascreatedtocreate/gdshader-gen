// heat_haze · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a Sprite2D, AnimatedSprite2D, TextureRect or any CanvasItem: Material > New ShaderMaterial > Shader > Load
// effects: heat haze

shader_type canvas_item;

group_uniforms heat;
uniform float heat_strength : hint_range(0.0, 20.0, 0.1) = 3.0;
uniform float heat_scale : hint_range(1.0, 60.0, 0.5) = 12.0;
uniform float heat_speed : hint_range(0.0, 5.0, 0.05) = 1.0;
uniform float heat_fade : hint_range(0.0, 1.0, 0.01) = 0.0;
group_uniforms;

varying vec4 vmodulate;

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float value_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	float a = hash12(i);
	float b = hash12(i + vec2(1.0, 0.0));
	float c = hash12(i + vec2(0.0, 1.0));
	float d = hash12(i + vec2(1.0, 1.0));
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

void vertex() {
	// keep the node's modulate, writing COLOR in fragment() would drop it
	vmodulate = COLOR;
}

void fragment() {
	vec2 uv = UV;
	vec2 px = TEXTURE_PIXEL_SIZE;
	float aspect = px.y / px.x;
	// heat haze
	{
		vec2 q = uv * heat_scale * vec2(aspect, 1.0) + vec2(0.0, TIME * heat_speed);
		vec2 n = vec2(value_noise(q), value_noise(q + vec2(5.2, 1.3))) - 0.5;
		uv += n * 2.0 * heat_strength * px * mix(1.0, uv.y, heat_fade);
	}
	vec4 col = texture(TEXTURE, uv);
	COLOR = col * vmodulate;
}
