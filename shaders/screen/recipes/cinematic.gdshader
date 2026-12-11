// cinematic · made with gdshader.iwascreatedtocreate.com · godot 4.x
// full screen effect: CanvasLayer > ColorRect (anchors Full Rect, mouse filter Ignore) > Material > New ShaderMaterial
// effects: brightness / contrast / saturation, split toning, vignette, film grain, letterbox

shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;

group_uniforms adjust;
uniform float adjust_brightness : hint_range(-1.0, 1.0, 0.01) = 0.0;
uniform float adjust_contrast : hint_range(0.0, 3.0, 0.01) = 1.1;
uniform float adjust_saturation : hint_range(0.0, 3.0, 0.01) = 0.9;
uniform float adjust_exposure : hint_range(-3.0, 3.0, 0.05) = 0.0;
uniform float adjust_gamma : hint_range(0.2, 3.0, 0.01) = 1.0;
group_uniforms;

group_uniforms splittone;
uniform vec4 splittone_shadows : source_color = vec4(0.1, 0.35, 0.55, 1.0);
uniform vec4 splittone_highlights : source_color = vec4(1.0, 0.72, 0.4, 1.0);
uniform float splittone_balance : hint_range(-1.0, 1.0, 0.01) = 0.0;
uniform float splittone_amount : hint_range(0.0, 1.0, 0.01) = 0.55;
group_uniforms;

// for a low health warning: red color, pulse on, drive vignette_intensity from the hp.
group_uniforms vignette;
uniform vec4 vignette_color : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform float vignette_intensity : hint_range(0.0, 1.0, 0.01) = 0.45;
uniform float vignette_radius : hint_range(0.0, 1.5, 0.01) = 0.95;
uniform float vignette_softness : hint_range(0.01, 1.5, 0.01) = 0.6;
uniform float vignette_pulse : hint_range(0.0, 10.0, 0.1) = 0.0;
group_uniforms;

group_uniforms grain;
uniform float grain_amount : hint_range(0.0, 0.6, 0.005) = 0.04;
uniform float grain_size : hint_range(1.0, 8.0, 0.5) = 1.0;
/** 0 = static noise */
uniform float grain_fps : hint_range(0.0, 60.0, 1.0) = 24.0;
uniform bool grain_colored = false;
group_uniforms;

// tween letterbox_size from 0 when a cutscene starts.
group_uniforms letterbox;
uniform float letterbox_size : hint_range(0.0, 0.5, 0.005) = 0.11;
uniform vec4 letterbox_color : source_color = vec4(0.0, 0.0, 0.0, 1.0);
group_uniforms;

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float luma(vec3 c) {
	return dot(c, vec3(0.299, 0.587, 0.114));
}

vec3 blend_soft_light(vec3 base, vec3 b) {
	return mix(2.0 * base * b + base * base * (1.0 - 2.0 * b), sqrt(max(base, vec3(0.0))) * (2.0 * b - 1.0) + 2.0 * base * (1.0 - b), step(0.5, b));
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
	// split toning
	{
		float k = smoothstep(0.0, 1.0, clamp(luma(col.rgb) + splittone_balance * 0.5, 0.0, 1.0));
		vec3 tone = mix(splittone_shadows.rgb, splittone_highlights.rgb, k);
		col.rgb = mix(col.rgb, blend_soft_light(col.rgb, tone), splittone_amount);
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
	// letterbox
	{
		float bar = max(step(buv.y, letterbox_size), step(1.0 - letterbox_size, buv.y));
		col.rgb = mix(col.rgb, letterbox_color.rgb, bar * letterbox_color.a);
	}
	COLOR = col;
}
