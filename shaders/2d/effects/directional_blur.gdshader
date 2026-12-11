// directional_blur · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a Sprite2D, AnimatedSprite2D, TextureRect or any CanvasItem: Material > New ShaderMaterial > Shader > Load
// effects: directional blur

shader_type canvas_item;

group_uniforms motionblur;
uniform float motionblur_angle : hint_range(-180.0, 180.0, 1.0) = 0.0;
uniform float motionblur_length : hint_range(0.0, 64.0, 0.5) = 14.0;
group_uniforms;

varying vec4 vmodulate;

vec4 src_sample(sampler2D tex, vec2 px, float t, vec2 p) {
	vec4 c = texture(tex, p);
	// outside the real texture is empty (the quad got bigger in vertex)
	c *= step(0.0, p.x) * step(p.x, 1.0) * step(0.0, p.y) * step(p.y, 1.0);
	return c;
}

// directional blur
vec4 fx_motionblur(sampler2D tex, vec2 px, float t, vec2 p) {
	vec2 dir = vec2(cos(radians(motionblur_angle)), sin(radians(motionblur_angle))) * motionblur_length * px;
	vec4 acc = vec4(0.0);
	for (int i = 0; i < 16; i++) {
		vec4 c = src_sample(tex, px, t, p + dir * (float(i) / 16.0 - 0.5));
		acc += vec4(c.rgb * c.a, c.a);
	}
	acc /= 16.0;
	return vec4(acc.a > 0.0 ? acc.rgb / acc.a : vec3(0.0), acc.a);
}

void vertex() {
	// grow the quad so effects can draw outside the sprite
	vec2 tex_size = 1.0 / TEXTURE_PIXEL_SIZE;
	VERTEX += (UV * 2.0 - 1.0) * 7.0;
	UV = (UV - 0.5) * (tex_size + 14.0) / tex_size + 0.5;
	// keep the node's modulate, writing COLOR in fragment() would drop it
	vmodulate = COLOR;
}

void fragment() {
	vec2 uv = UV;
	vec2 px = TEXTURE_PIXEL_SIZE;
	vec4 col = fx_motionblur(TEXTURE, px, TIME, uv);
	COLOR = col * vmodulate;
}
