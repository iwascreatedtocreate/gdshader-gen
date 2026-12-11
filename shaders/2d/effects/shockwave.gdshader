// shockwave · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a Sprite2D, AnimatedSprite2D, TextureRect or any CanvasItem: Material > New ShaderMaterial > Shader > Load
// effects: shockwave

shader_type canvas_item;

// set Mode to manual and tween shockwave_progress 0 → 1 from code on an explosion. move shockwave_center to the hit point (0..1 of the screen).
group_uniforms shockwave;
uniform float shockwave_speed : hint_range(0.05, 4.0, 0.05) = 0.7;
uniform vec2 shockwave_center = vec2(0.5, 0.5);
uniform float shockwave_strength : hint_range(0.0, 64.0, 0.5) = 18.0;
uniform float shockwave_thickness : hint_range(0.01, 0.5, 0.005) = 0.08;
uniform float shockwave_size : hint_range(0.1, 2.0, 0.01) = 0.9;
group_uniforms;

varying vec4 vmodulate;

void vertex() {
	// keep the node's modulate, writing COLOR in fragment() would drop it
	vmodulate = COLOR;
}

void fragment() {
	vec2 uv = UV;
	vec2 px = TEXTURE_PIXEL_SIZE;
	float aspect = px.y / px.x;
	// shockwave
	{
		float prog = fract(TIME * shockwave_speed);
		vec2 d = uv - shockwave_center;
		d.x *= aspect;
		float r = length(d);
		float x = (r - prog * shockwave_size) / shockwave_thickness;
		float ring = clamp(1.0 - abs(x), 0.0, 1.0);
		ring = ring * ring * (3.0 - 2.0 * ring) * (1.0 - prog);
		vec2 dir = r > 0.0 ? d / r : vec2(0.0);
		uv -= dir * px * ring * shockwave_strength;
	}
	vec4 col = texture(TEXTURE, uv);
	COLOR = col * vmodulate;
}
