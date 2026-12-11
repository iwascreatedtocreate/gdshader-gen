// sharpen · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a Sprite2D, AnimatedSprite2D, TextureRect or any CanvasItem: Material > New ShaderMaterial > Shader > Load
// effects: sharpen

shader_type canvas_item;

group_uniforms sharpen;
uniform float sharpen_amount : hint_range(0.0, 3.0, 0.05) = 0.8;
uniform float sharpen_radius : hint_range(0.5, 3.0, 0.1) = 1.0;
group_uniforms;

varying vec4 vmodulate;

vec4 src_sample(sampler2D tex, vec2 px, float t, vec2 p) {
	vec4 c = texture(tex, p);
	return c;
}

// sharpen
vec4 fx_sharpen(sampler2D tex, vec2 px, float t, vec2 p) {
	vec4 c = src_sample(tex, px, t, p);
	vec2 o = px * sharpen_radius;
	vec3 n = src_sample(tex, px, t, p + vec2(o.x, 0.0)).rgb + src_sample(tex, px, t, p - vec2(o.x, 0.0)).rgb + src_sample(tex, px, t, p + vec2(0.0, o.y)).rgb + src_sample(tex, px, t, p - vec2(0.0, o.y)).rgb;
	return vec4(clamp(c.rgb + (c.rgb * 4.0 - n) * sharpen_amount, 0.0, 1.0), c.a);
}

void vertex() {
	// keep the node's modulate, writing COLOR in fragment() would drop it
	vmodulate = COLOR;
}

void fragment() {
	vec2 uv = UV;
	vec2 px = TEXTURE_PIXEL_SIZE;
	vec4 col = fx_sharpen(TEXTURE, px, TIME, uv);
	COLOR = col * vmodulate;
}
