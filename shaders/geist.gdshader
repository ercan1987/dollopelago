shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, shadows_disabled;
// Vorschau beim Bauen: genau die Form, die gleich entsteht. Die Maße kommen aus dem Shader, so braucht es kein neues Netz je Bild
uniform vec4 farbe : source_color = vec4(1.0);
uniform float stark = 1.0;           // 0.6 nur gezeigt, 1 beim Drücken
uniform vec3 dehn = vec3(0.0);       // schiebt die Hälften des Netzes auseinander, die runden Kanten bleiben rund
uniform float ring = 0.0;            // Radius der Ringmauer
uniform float bogen = 0.0;           // Höhe des Brückenbogens
uniform float dick = 0.0;            // legt sich als Hülle um etwas, das schon da steht
varying vec3 wp;
void vertex() {
	VERTEX += sign(VERTEX) * dehn + NORMAL * dick; VERTEX.y += bogen * 4.0 * (0.25 - VERTEX.z * VERTEX.z);
	if (ring > 0.0) VERTEX.xz += UV * ring;
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	float nah = smoothstep(0.7, 4.5, length(VERTEX));      // dicht vor den Augen fast durchsichtig, sonst steht man im Nebel
	float r = pow(1.0 - abs(dot(normalize(NORMAL), normalize(VIEW))), 1.6);
	float s = fract(wp.y * 1.25 - TIME * 0.35); float band = smoothstep(0.0, 0.08, s) * smoothstep(0.30, 0.20, s);
	ALBEDO = mix(farbe.rgb, vec3(1.0), clamp(r * 0.65 + band * 0.18, 0.0, 1.0));
	float hinten = FRONT_FACING ? 1.0 : 0.45;
	ALPHA = clamp((mix(0.05, 0.40, nah) + r * mix(0.16, 0.55, nah) + band * mix(0.05, 0.15, nah)) * stark * hinten, 0.0, 0.92);
}
