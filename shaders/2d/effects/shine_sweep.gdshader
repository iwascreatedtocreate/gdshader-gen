// shine_sweep · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a Sprite2D, AnimatedSprite2D, TextureRect or any CanvasItem: Material > New ShaderMaterial > Shader > Load
// effects: shine sweep

shader_type canvas_item;

group_uniforms shine;
uniform vec4 shine_color : source_color = vec4(1.0, 1.0, 1.0, 0.85);
uniform float shine_width : hint_range(0.01, 0.5, 0.005) = 0.1;
uniform float shine_softness : hint_range(0.0, 1.0, 0.01) = 0.5;
uniform float shine_angle : hint_range(-90.0, 90.0, 1.0) = 25.0;
uniform float shine_speed : hint_range(0.1, 5.0, 0.05) = 1.2;
uniform float shine_pause : hint_range(0.0, 6.0, 0.1) = 1.5;
group_uniforms;

varying vec4 vmodulate;

vec2 rotate2d(vec2 p, float a) {
	float s = sin(a);
	float c = cos(a);
	return vec2(c * p.x - s * p.y, s * p.x + c * p.y);
}

void vertex() {
	// keep the node's modulate, writing COLOR in fragment() would drop it
	vmodulate = COLOR;
}

void fragment() {
	vec2 uv = UV;
	vec4 col = texture(TEXTURE, uv);
	// shine sweep
	{
		float period = 1.0 / shine_speed + shine_pause;
		float ph = mod(TIME, period) * shine_speed;
		vec2 d = rotate2d(uv - 0.5, radians(shine_angle));
		float pos = mix(-0.8 - shine_width, 0.8 + shine_width, ph);
		float band = 1.0 - smoothstep(shine_width * (1.0 - shine_softness), shine_width, abs(d.x - pos));
		col.rgb += shine_color.rgb * band * shine_color.a;
	}
	COLOR = col * vmodulate;
}
