shader_type spatial;

uniform sampler2D map;

void fragment() {
	ALBEDO = texture(map, UV).xyz;
}
