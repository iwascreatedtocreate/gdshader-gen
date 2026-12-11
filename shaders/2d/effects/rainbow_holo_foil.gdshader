// rainbow_holo_foil · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a Sprite2D, AnimatedSprite2D, TextureRect or any CanvasItem: Material > New ShaderMaterial > Shader > Load
// effects: rainbow / holo foil

shader_type canvas_item;

group_uniforms rainbow;
uniform float rainbow_amount : hint_range(0.0, 1.0, 0.01) = 0.45;
uniform float rainbow_scale : hint_range(0.1, 10.0, 0.05) = 1.5;
uniform float rainbow_angle : hint_range(-180.0, 180.0, 1.0) = 35.0;
uniform float rainbow_speed : hint_range(-2.0, 2.0, 0.01) = 0.25;
uniform float rainbow_saturation : hint_range(0.0, 1.0, 0.01) = 0.7;
group_uniforms;

varying vec4 vmodulate;

vec2 rotate2d(vec2 p, float a) {
	float s = sin(a);
	float c = cos(a);
	return vec2(c * p.x - s * p.y, s * p.x + c * p.y);
}

vec3 hsv_to_rgb(vec3 c) {
	vec4 k = vec4(1.0, 2.0 / 3.0, 1.0 / 3.0, 3.0);
	vec3 p = abs(fract(c.xxx + k.xyz) * 6.0 - k.www);
	return c.z * mix(k.xxx, clamp(p - k.xxx, 0.0, 1.0), c.y);
}

vec3 blend_overlay(vec3 base, vec3 b) {
	return mix(2.0 * base * b, 1.0 - 2.0 * (1.0 - base) * (1.0 - b), step(0.5, base));
}

void vertex() {
	// keep the node's modulate, writing COLOR in fragment() would drop it
	vmodulate = COLOR;
}

void fragment() {
	vec2 uv = UV;
	vec2 buv = uv;
	vec4 col = texture(TEXTURE, uv);
	// rainbow / holo foil
	{
		vec2 d = rotate2d(buv - 0.5, radians(rainbow_angle));
		vec3 rb = hsv_to_rgb(vec3(fract(d.x * rainbow_scale + TIME * rainbow_speed), rainbow_saturation, 1.0));
		col.rgb = mix(col.rgb, blend_overlay(col.rgb, rb), rainbow_amount);
	}
	COLOR = col * vmodulate;
}
