shader_type canvas_item;
// Chaleco gastado: conserva cuadros, silueta, animación y escala del Samuel original.
void fragment() {
	vec4 pixel = texture(TEXTURE, UV);
	vec2 cell = fract(UV * vec2(4.0, 8.0));
	if (cell.y > 0.43 && cell.y < 0.76 && pixel.b > pixel.r * 1.25 && pixel.b > pixel.g * 1.05) {
		float light = max(pixel.r, max(pixel.g, pixel.b));
		pixel.rgb = vec3(0.72, 0.69, 0.35) * light;
		if (cell.y > 0.58 && cell.y < 0.63) {
			pixel.rgb = vec3(0.72, 0.74, 0.65) * light;
		}
	}
	COLOR = pixel;
}
