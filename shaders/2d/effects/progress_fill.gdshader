// progress_fill · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a Sprite2D, AnimatedSprite2D, TextureRect or any CanvasItem: Material > New ShaderMaterial > Shader > Load
// effects: progress fill

shader_type canvas_item;

// set progress_value from code (0..1). works on TextureRect and Sprite2D.
group_uniforms progress;
uniform float progress_value : hint_range(0.0, 1.0, 0.005) = 0.65;
uniform vec4 progress_dim : source_color = vec4(0.0, 0.0, 0.0, 0.65);
uniform float progress_softness : hint_range(0.0, 0.05, 0.001) = 0.002;
group_uniforms;

varying vec4 vmodulate;

void vertex() {
	// keep the node's modulate, writing COLOR in fragment() would drop it
	vmodulate = COLOR;
}

void fragment() {
	vec2 uv = UV;
	vec4 col = texture(TEXTURE, uv);
	// progress fill
	{
		float pv = fract(atan(uv.x - 0.5, 0.5 - uv.y) / TAU + 1.0);
		float filled = 1.0 - smoothstep(progress_value - progress_softness, progress_value + progress_softness, pv);
		col.rgb = mix(mix(col.rgb, progress_dim.rgb, progress_dim.a), col.rgb, filled);
	}
	COLOR = col * vmodulate;
}
