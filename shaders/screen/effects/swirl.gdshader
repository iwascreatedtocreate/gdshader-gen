// swirl · made with gdshader.iwascreatedtocreate.com · godot 4.x
// full screen effect: CanvasLayer > ColorRect (anchors Full Rect, mouse filter Ignore) > Material > New ShaderMaterial
// effects: swirl

shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;

group_uniforms swirl;
uniform vec2 swirl_center = vec2(0.5, 0.5);
uniform float swirl_radius : hint_range(0.01, 1.0, 0.01) = 0.45;
uniform float swirl_angle : hint_range(-20.0, 20.0, 0.1) = 4.0;
/** 0 keeps the twist still */
uniform float swirl_speed : hint_range(0.0, 5.0, 0.05) = 0.0;
group_uniforms;

vec2 rotate2d(vec2 p, float a) {
	float s = sin(a);
	float c = cos(a);
	return vec2(c * p.x - s * p.y, s * p.x + c * p.y);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 px = SCREEN_PIXEL_SIZE;
	float aspect = px.y / px.x;
	// swirl
	{
		vec2 d = uv - swirl_center;
		d.x *= aspect;
		float k = clamp(1.0 - length(d) / swirl_radius, 0.0, 1.0);
		float amt = swirl_angle * (swirl_speed > 0.0 ? sin(TIME * swirl_speed) : 1.0);
		d = rotate2d(d, amt * k * k);
		d.x /= aspect;
		uv = swirl_center + d;
	}
	vec4 col = textureLod(screen_texture, uv, 0.0);
	COLOR = col;
}
