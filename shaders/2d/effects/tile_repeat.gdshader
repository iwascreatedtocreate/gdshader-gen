// tile_repeat · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a Sprite2D, AnimatedSprite2D, TextureRect or any CanvasItem: Material > New ShaderMaterial > Shader > Load
// effects: tile / repeat

shader_type canvas_item;

// on a sprite this only works on a whole texture, not an atlas region.
group_uniforms tile;
uniform vec2 tile_count = vec2(2.0, 2.0);
group_uniforms;

varying vec4 vmodulate;

void vertex() {
	// keep the node's modulate, writing COLOR in fragment() would drop it
	vmodulate = COLOR;
}

void fragment() {
	vec2 uv = UV;
	// tile / repeat
	{
		uv = fract(uv * tile_count);
	}
	vec4 col = texture(TEXTURE, uv);
	COLOR = col * vmodulate;
}
