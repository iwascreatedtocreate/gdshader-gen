// transition · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a Sprite2D, AnimatedSprite2D, TextureRect or any CanvasItem: Material > New ShaderMaterial > Shader > Load
// effects: transition

shader_type canvas_item;

// put it on a ColorRect in a CanvasLayer on top, then tween transition_progress 0 → 1, change scene, tween back.
group_uniforms transition;
uniform float transition_progress : hint_range(0.0, 1.0, 0.005) = 0.5;
uniform vec4 transition_color : source_color = vec4(0.02, 0.02, 0.04, 1.0);
uniform float transition_softness : hint_range(0.0, 0.5, 0.005) = 0.04;
uniform vec2 transition_center = vec2(0.5, 0.5);
uniform bool transition_invert = false;
group_uniforms;

varying vec4 vmodulate;

void vertex() {
	// keep the node's modulate, writing COLOR in fragment() would drop it
	vmodulate = COLOR;
}

void fragment() {
	vec2 uv = UV;
	vec2 buv = uv;
	vec2 px = TEXTURE_PIXEL_SIZE;
	float aspect = px.y / px.x;
	vec4 col = texture(TEXTURE, uv);
	// transition
	{
		vec2 d = buv - transition_center;
		d.x *= aspect;
		float rad = (1.0 - transition_progress) * (length(vec2(aspect, 1.0)) + transition_softness);
		float m = smoothstep(rad - transition_softness, rad + transition_softness, length(d));
		m = transition_invert ? 1.0 - m : m;
		col.rgb = mix(col.rgb, transition_color.rgb, m * transition_color.a);
	}
	COLOR = col * vmodulate;
}
