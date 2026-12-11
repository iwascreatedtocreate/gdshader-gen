// scanlines · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a Sprite2D, AnimatedSprite2D, TextureRect or any CanvasItem: Material > New ShaderMaterial > Shader > Load
// effects: scanlines

shader_type canvas_item;

group_uniforms scanlines;
uniform float scanlines_spacing : hint_range(1.0, 16.0, 0.5) = 3.0;
uniform float scanlines_intensity : hint_range(0.0, 1.0, 0.01) = 0.35;
uniform float scanlines_thickness : hint_range(0.05, 1.0, 0.01) = 0.5;
uniform float scanlines_speed : hint_range(-60.0, 60.0, 0.5) = 0.0;
group_uniforms;

varying vec4 vmodulate;

void vertex() {
	// keep the node's modulate, writing COLOR in fragment() would drop it
	vmodulate = COLOR;
}

void fragment() {
	vec2 uv = UV;
	vec2 px = TEXTURE_PIXEL_SIZE;
	vec4 col = texture(TEXTURE, uv);
	// scanlines
	{
		float pos = uv.y / px.y + TIME * scanlines_speed;
		float w = 0.5 + 0.5 * cos(fract(pos / scanlines_spacing) * TAU);
		col.rgb *= 1.0 - smoothstep(1.0 - scanlines_thickness, 1.0, w) * scanlines_intensity;
	}
	COLOR = col * vmodulate;
}
