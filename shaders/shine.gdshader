shader_type canvas_item;
// Brillo que cruza un botón en diagonal cada pocos segundos.
// Se usa en un ColorRect encima del botón (UI.add_shine); un solo material para todos.
// Los botones de más abajo/derecha brillan un poco después (desfase por posición en pantalla).

uniform float speed = 0.22;          // vueltas por segundo
uniform float width = 0.09;          // ancho de la franja
uniform vec4 tint : source_color = vec4(1.0, 0.97, 0.85, 0.55);

void fragment() {
	float phase = fract(TIME * speed - FRAGCOORD.x * 0.00012 - FRAGCOORD.y * 0.00025);
	// La franja recorre de -0.4 a 2.6: la mayor parte de la vuelta está fuera (descanso).
	float pos = mix(-0.4, 2.6, phase);
	float x = UV.x + (1.0 - UV.y) * 0.35;
	float band = 1.0 - smoothstep(0.0, width, abs(x - pos));
	// Se apaga en las puntas y abajo para seguir la forma de pastilla.
	float edge = smoothstep(0.0, 0.12, UV.x) * smoothstep(1.0, 0.88, UV.x) * smoothstep(1.0, 0.55, UV.y);
	COLOR = vec4(tint.rgb, tint.a * band * edge);
}
