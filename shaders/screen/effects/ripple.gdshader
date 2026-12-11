// ripple · made with gdshader.iwascreatedtocreate.com · godot 4.x
// full screen effect: CanvasLayer > ColorRect (anchors Full Rect, mouse filter Ignore) > Material > New ShaderMaterial
// effects: ripple

shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;

group_uniforms ripple;
uniform vec2 ripple_center = vec2(0.5, 0.5);
uniform float ripple_amplitude : hint_range(0.0, 32.0, 0.25) = 5.0;
uniform float ripple_frequency : hint_range(1.0, 60.0, 0.5) = 16.0;
uniform float ripple_speed : hint_range(0.0, 20.0, 0.1) = 5.0;
uniform float ripple_falloff : hint_range(0.0, 10.0, 0.1) = 2.0;
group_uniforms;

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 px = SCREEN_PIXEL_SIZE;
	float aspect = px.y / px.x;
	// ripple
	{
		vec2 d = uv - ripple_center;
		d.x *= aspect;
		float r = length(d);
		vec2 dir = r > 0.0 ? d / r : vec2(0.0);
		float off = sin(r * ripple_frequency * TAU - TIME * ripple_speed) * ripple_amplitude * exp(-r * ripple_falloff);
		uv += dir * off * px;
	}
	vec4 col = textureLod(screen_texture, uv, 0.0);
	COLOR = col;
}
