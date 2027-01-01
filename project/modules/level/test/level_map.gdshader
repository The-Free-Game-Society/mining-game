shader_type canvas_item;
uniform sampler2D material_r;
uniform sampler2D material_g;
uniform sampler2D material_b;

void fragment() {
	vec3 color = COLOR.rgb;
	COLOR.rgba = mix(mix(mix(vec4(0.0), 
	texture(material_r, SCREEN_UV), color.r), 
	texture(material_g, SCREEN_UV), color.g),
	texture(material_b, SCREEN_UV), color.b);
}
