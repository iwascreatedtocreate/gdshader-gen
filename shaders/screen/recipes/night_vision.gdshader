// night_vision · made with gdshader.iwascreatedtocreate.com · godot 4.x
// full screen effect: CanvasLayer > ColorRect (anchors Full Rect, mouse filter Ignore) > Material > New ShaderMaterial
// effects: brightness / contrast / saturation, gradient map, scanlines, vignette, film grain

shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;

group_uniforms adjust;
uniform float adjust_brightness : hint_range(-1.0, 1.0, 0.01) = 0.0;
uniform float adjust_contrast : hint_range(0.0, 3.0, 0.01) = 1.2;
uniform float adjust_saturation : hint_range(0.0, 3.0, 0.01) = 1.0;
uniform float adjust_exposure : hint_range(-3.0, 3.0, 0.05) = 0.8;
uniform float adjust_gamma : hint_range(0.2, 3.0, 0.01) = 1.0;
group_uniforms;

group_uniforms gradmap;
uniform vec4 gradmap_c1 : source_color = vec4(0.0, 0.04, 0.0, 1.0);
uniform vec4 gradmap_c2 : source_color = vec4(0.15, 0.75, 0.2, 1.0);
uniform vec4 gradmap_c3 : source_color = vec4(0.85, 1.0, 0.8, 1.0);
uniform float gradmap_amount : hint_range(0.0, 1.0, 0.01) = 1.0;
/** Scrolls the gradient, nice for lava and energy */
uniform float gradmap_cycle : hint_range(-2.0, 2.0, 0.01) = 0.0;
group_uniforms;

group_uniforms scanlines;
uniform float scanlines_spacing : hint_range(1.0, 16.0, 0.5) = 2.0;
uniform float scanlines_intensity : hint_range(0.0, 1.0, 0.01) = 0.25;
uniform float scanlines_thickness : hint_range(0.05, 1.0, 0.01) = 0.5;
uniform float scanlines_speed : hint_range(-60.0, 60.0, 0.5) = 0.0;
group_uniforms;

// for a low health warning: red color, pulse on, drive vignette_intensity from the hp.
group_uniforms vignette;
uniform vec4 vignette_color : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform float vignette_intensity : hint_range(0.0, 1.0, 0.01) = 0.9;
uniform float vignette_radius : hint_range(0.0, 1.5, 0.01) = 0.85;
uniform float vignette_softness : hint_range(0.01, 1.5, 0.01) = 0.6;
uniform float vignette_pulse : hint_range(0.0, 10.0, 0.1) = 0.0;
group_uniforms;

group_uniforms grain;
uniform float grain_amount : hint_range(0.0, 0.6, 0.005) = 0.16;
uniform float grain_size : hint_range(1.0, 8.0, 0.5) = 1.0;
/** 0 = static noise */
uniform float grain_fps : hint_range(0.0, 60.0, 1.0) = 24.0;
uniform bool grain_colored = false;
group_uniforms;

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float luma(vec3 c) {
	return dot(c, vec3(0.299, 0.587, 0.114));
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 buv = uv;
	vec2 px = SCREEN_PIXEL_SIZE;
	float aspect = px.y / px.x;
	vec4 col = textureLod(screen_texture, uv, 0.0);
	// brightness / contrast / saturation
	{
		col.rgb *= exp2(adjust_exposure);
		col.rgb += adjust_brightness;
		col.rgb = (col.rgb - 0.5) * adjust_contrast + 0.5;
		col.rgb = mix(vec3(luma(col.rgb)), col.rgb, adjust_saturation);
		col.rgb = pow(max(col.rgb, vec3(0.0)), vec3(1.0 / adjust_gamma));
	}
	// gradient map
	{
		float l = clamp(luma(col.rgb), 0.0, 1.0);
		l = gradmap_cycle != 0.0 ? fract(l + TIME * gradmap_cycle) : l;
		float seg = l * 2.0;
		vec3 g = gradmap_c1.rgb;
		g = mix(g, gradmap_c2.rgb, clamp(seg - 0.0, 0.0, 1.0));
		g = mix(g, gradmap_c3.rgb, clamp(seg - 1.0, 0.0, 1.0));
		col.rgb = mix(col.rgb, g, gradmap_amount);
	}
	// scanlines
	{
		float pos = uv.y / px.y + TIME * scanlines_speed;
		float w = 0.5 + 0.5 * cos(fract(pos / scanlines_spacing) * TAU);
		col.rgb *= 1.0 - smoothstep(1.0 - scanlines_thickness, 1.0, w) * scanlines_intensity;
	}
	// vignette
	{
		vec2 d = buv - 0.5;
		d.x *= aspect;
		float v = smoothstep(vignette_radius - vignette_softness, vignette_radius, length(d) * 1.4142);
		float k = vignette_intensity * (vignette_pulse > 0.0 ? 0.7 + 0.3 * sin(TIME * vignette_pulse) : 1.0);
		col.rgb = mix(col.rgb, vignette_color.rgb, clamp(v * k, 0.0, 1.0) * vignette_color.a);
	}
	// film grain
	{
		vec2 g = floor((uv / px) / grain_size);
		float tt = floor(TIME * grain_fps);
		vec3 n = grain_colored ? vec3(hash12(g + tt * 17.31), hash12(g + tt * 17.31 + 3.7), hash12(g + tt * 17.31 + 7.9)) : vec3(hash12(g + tt * 17.31));
		col.rgb += (n - 0.5) * grain_amount;
	}
	COLOR = col;
}
