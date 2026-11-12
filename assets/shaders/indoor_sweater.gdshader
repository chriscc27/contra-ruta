shader_type canvas_item;
// Transforma temporalmente la chamarra azul marino de Samuel en una chompa clara de casa
// mientras está en su cuarto antes de recoger la chamarra.

void fragment() {
	vec4 pixel = texture(TEXTURE, UV);
	vec2 cell = fract(UV * vec2(4.0, 8.0));
	bool in_torso = cell.y > 0.34 && cell.y < 0.67;
	bool is_navy_jacket = pixel.a > 0.5 && pixel.b > pixel.r + 0.035 && pixel.b < 0.32 && pixel.g < 0.25;
	if (in_torso && is_navy_jacket) {
		float shade = clamp(pixel.b * 3.1, 0.38, 1.0);
		pixel.rgb = vec3(0.76, 0.72, 0.63) * shade;
	}
	COLOR = pixel;
}
