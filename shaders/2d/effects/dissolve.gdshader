// dissolve · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a Sprite2D, AnimatedSprite2D, TextureRect or any CanvasItem: Material > New ShaderMaterial > Shader > Load
// effects: dissolve

shader_type canvas_item;

// tween dissolve_amount 0 → 1 to make it disappear, 1 → 0 to make it appear.
group_uniforms dissolve;
uniform float dissolve_amount : hint_range(0.0, 1.0, 0.01) = 0.4;
uniform float dissolve_scale : hint_range(1.0, 64.0, 0.5) = 10.0;
uniform float dissolve_edge : hint_range(0.0, 0.3, 0.005) = 0.06;
uniform vec4 dissolve_edge_color : source_color = vec4(1.0, 0.55, 0.1, 1.0);
uniform float dissolve_edge_boost : hint_range(1.0, 4.0, 0.05) = 1.5;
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

float fbm(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	for (int i = 0; i < 4; i++) {
		v += a * value_noise(p);
		p = p * 2.03 + vec2(17.0, 9.2);
		a *= 0.5;
	}
	return v / 0.9375;
}

void vertex() {
	// keep the node's modulate, writing COLOR in fragment() would drop it
	vmodulate = COLOR;
}

void fragment() {
	vec2 uv = UV;
	vec2 px = TEXTURE_PIXEL_SIZE;
	float aspect = px.y / px.x;
	vec4 col = texture(TEXTURE, uv);
	// dissolve
	{
		float n = fbm(uv * vec2(aspect, 1.0) * dissolve_scale);
		float cut = dissolve_amount * (1.0 + dissolve_edge) - dissolve_edge;
		float vis = step(cut, n);
		float edge = vis * (1.0 - step(cut + dissolve_edge, n)) * step(0.001, dissolve_amount);
		col.rgb = mix(col.rgb, dissolve_edge_color.rgb * dissolve_edge_boost, edge * dissolve_edge_color.a);
		col.a *= vis;
	}
	COLOR = col * vmodulate;
}
