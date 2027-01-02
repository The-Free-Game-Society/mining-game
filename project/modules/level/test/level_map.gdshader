shader_type canvas_item;
uniform sampler2D material_r : repeat_enable;
uniform sampler2D material_g : repeat_enable;
uniform sampler2D material_b : repeat_enable;
uniform vec2 scroll_uv = vec2(0.0);

void fragment() {
	vec3 color = COLOR.rgb;
	vec2 uv = SCREEN_UV + scroll_uv;
	COLOR.rgba = mix(mix(mix(vec4(0.0),
	texture(material_r, uv), color.r),
	texture(material_g, uv), color.g),
	texture(material_b, uv), color.b);
}
