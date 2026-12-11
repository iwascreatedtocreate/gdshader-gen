// hit_flash · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a Sprite2D, AnimatedSprite2D, TextureRect or any CanvasItem: Material > New ShaderMaterial > Shader > Load
// effects: hit flash

shader_type canvas_item;

// tween it from code: create_tween().tween_property(material, "shader_parameter/flash_amount", 0.0, 0.15).from(1.0)
group_uniforms flash;
uniform vec4 flash_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
/** 0 = off, 1 = full color. animate this from code */
uniform float flash_amount : hint_range(0.0, 1.0, 0.01) = 0.0;
group_uniforms;

varying vec4 vmodulate;

void vertex() {
	// keep the node's modulate, writing COLOR in fragment() would drop it
	vmodulate = COLOR;
}

void fragment() {
	vec2 uv = UV;
	vec4 col = texture(TEXTURE, uv);
	// hit flash
	{
		col.rgb = mix(col.rgb, flash_color.rgb, flash_amount * flash_color.a);
	}
	COLOR = col * vmodulate;
}
