shader_type canvas_item;
render_mode unshaded;

// 0: silueta sólida; 1: metal de la reja; 2: hojas verdes; 3: tronco.
uniform int cutout_mode : hint_range(0, 3) = 0;

void fragment() {
	vec4 source = texture(TEXTURE, UV);
	float keep = 1.0;
	if (cutout_mode == 1) {
		// El pavimento o césped entre barrotes permanece transparente.
		bool metal = source.b >= source.r * 0.93 && source.b >= source.g * 0.86;
		keep = metal ? 1.0 : 0.0;
	} else if (cutout_mode == 2) {
		bool leaf = source.g > source.r * 1.03 && source.g > source.b * 1.17;
		bool outline = max(max(source.r, source.g), source.b) < 0.20;
		keep = leaf || outline ? 1.0 : 0.0;
	} else if (cutout_mode == 3) {
		bool bark = source.r > source.g * 1.04 && source.g > source.b * 1.10;
		bool dark = max(max(source.r, source.g), source.b) < 0.42;
		keep = dark && (bark || source.r < 0.18) ? 1.0 : 0.0;
	}
	COLOR = vec4(source.rgb, source.a * keep);
}
