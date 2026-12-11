// wind_grass · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a Sprite2D, AnimatedSprite2D, TextureRect or any CanvasItem: Material > New ShaderMaterial > Shader > Load
// effects: wind sway

shader_type canvas_item;

// each instance gets its own phase from its x position, so a field of grass does not move in sync.
group_uniforms sway;
uniform float sway_strength : hint_range(0.0, 64.0, 0.5) = 10.0;
uniform float sway_speed : hint_range(0.0, 10.0, 0.05) = 1.6;
/** How much the world position changes the phase */
uniform float sway_variation : hint_range(0.0, 1.0, 0.01) = 0.5;
group_uniforms;

varying vec4 vmodulate;

void vertex() {
	vec2 base_uv = UV;
	// wind sway
	{
		float w = 1.0 - base_uv.y;
		float phase = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).x * 0.05 * sway_variation;
		float s = sin(TIME * sway_speed + phase) * 0.7 + sin(TIME * sway_speed * 2.3 + phase * 1.7) * 0.3;
		VERTEX.x += s * sway_strength * w;
	}
	// keep the node's modulate, writing COLOR in fragment() would drop it
	vmodulate = COLOR;
}

void fragment() {
	vec2 uv = UV;
	vec4 col = texture(TEXTURE, uv);
	COLOR = col * vmodulate;
}
