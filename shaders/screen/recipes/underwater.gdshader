// underwater · made with gdshader.iwascreatedtocreate.com · godot 4.x
// full screen effect: CanvasLayer > ColorRect (anchors Full Rect, mouse filter Ignore) > Material > New ShaderMaterial
// effects: wave, heat haze, tint, vignette

shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;

group_uniforms wave;
uniform float wave_amplitude : hint_range(0.0, 32.0, 0.25) = 3.0;
uniform float wave_frequency : hint_range(0.0, 20.0, 0.1) = 2.0;
uniform float wave_speed : hint_range(-10.0, 10.0, 0.05) = 1.5;
group_uniforms;

group_uniforms heat;
uniform float heat_strength : hint_range(0.0, 20.0, 0.1) = 2.0;
uniform float heat_scale : hint_range(1.0, 60.0, 0.5) = 8.0;
uniform float heat_speed : hint_range(0.0, 5.0, 0.05) = 0.6;
uniform float heat_fade : hint_range(0.0, 1.0, 0.01) = 0.0;
group_uniforms;

group_uniforms tint;
uniform vec4 tint_color : source_color = vec4(0.2, 0.55, 0.75, 1.0);
uniform float tint_amount : hint_range(0.0, 1.0, 0.01) = 0.55;
group_uniforms;

// for a low health warning: red color, pulse on, drive vignette_intensity from the hp.
group_uniforms vignette;
uniform vec4 vignette_color : source_color = vec4(0.0, 0.08, 0.15, 1.0);
uniform float vignette_intensity : hint_range(0.0, 1.0, 0.01) = 0.7;
uniform float vignette_radius : hint_range(0.0, 1.5, 0.01) = 0.95;
uniform float vignette_softness : hint_range(0.01, 1.5, 0.01) = 0.6;
uniform float vignette_pulse : hint_range(0.0, 10.0, 0.1) = 0.0;
group_uniforms;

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

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 buv = uv;
	vec2 px = SCREEN_PIXEL_SIZE;
	float aspect = px.y / px.x;
	// wave
	{
		float w = TIME * wave_speed;
		uv.x += sin(uv.y * wave_frequency * TAU + w) * wave_amplitude * px.x;
		uv.y += sin(uv.x * wave_frequency * TAU + w) * wave_amplitude * px.y;
	}
	// heat haze
	{
		vec2 q = uv * heat_scale * vec2(aspect, 1.0) + vec2(0.0, TIME * heat_speed);
		vec2 n = vec2(value_noise(q), value_noise(q + vec2(5.2, 1.3))) - 0.5;
		uv += n * 2.0 * heat_strength * px * mix(1.0, uv.y, heat_fade);
	}
	vec4 col = textureLod(screen_texture, uv, 0.0);
	// tint
	{
		col.rgb = mix(col.rgb, col.rgb * tint_color.rgb, tint_amount * tint_color.a);
	}
	// vignette
	{
		vec2 d = buv - 0.5;
		float v = smoothstep(vignette_radius - vignette_softness, vignette_radius, length(d) * 1.4142);
		float k = vignette_intensity * (vignette_pulse > 0.0 ? 0.7 + 0.3 * sin(TIME * vignette_pulse) : 1.0);
		col.rgb = mix(col.rgb, vignette_color.rgb, clamp(v * k, 0.0, 1.0) * vignette_color.a);
	}
	COLOR = col;
}
