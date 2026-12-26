shader_type spatial;
render_mode ambient_light_disabled, cull_disabled, specular_disabled, skip_vertex_transform;
// Gras: unten die Farbe des Bodens, oben heller. Weicht dem Spieler aus und schrumpft in der Ferne weg
uniform float nacht = 0.0;
uniform float sonne = 0.3;
uniform vec3 du = vec3(0.0);
uniform vec4 ziel = vec4(0.0);
uniform vec4 zielf = vec4(0.0);
varying vec3 f;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz; float bl = step(COLOR.a, 0.75); float hoch = VERTEX.y; vec3 v = VERTEX;
	if (bl > 0.5 && INSTANCE_CUSTOM.a < 0.5) v = vec3(0.0);
	float k = smoothstep(31.0, 21.0, length(o.xz - CAMERA_POSITION_WORLD.xz));
	vec3 p = (MODEL_MATRIX * vec4(v * k, 1.0)).xyz; float bo = sin(TIME * 1.3 + o.x * 0.35 + o.z * 0.22) * 0.5 + sin(TIME * 2.9 + o.x * 1.7) * 0.2 + 0.25;
	vec3 weg = p - du; weg.y = 0.0; float l = length(weg); p.xz += vec2(0.8, 0.5) * bo * hoch * 0.36 * k;
	p += normalize(weg + 0.001) * smoothstep(1.1, 0.2, l) * hoch; p.y -= smoothstep(1.0, 0.1, l) * hoch * 0.6;
	VERTEX = (VIEW_MATRIX * vec4(p, 1.0)).xyz; NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
	vec3 c = COLOR.rgb; c *= mix(1.0, 0.80, smoothstep(0.62, 0.92, dot(c, vec3(0.3334)))); float s = clamp(hoch * 2.6, 0.0, 1.0); f = COLOR.a < 0.45 ? vec3(1.0, 0.77, 0.25) : bl > 0.5 ? INSTANCE_CUSTOM.rgb : mix(c * 0.90, min(c * 1.22 + vec3(0.07, 0.06, 0.0), vec3(1.0)), s);
	if (zielf.a > 0.0) { vec3 zd = o - ziel.xyz; float l = (ziel.w < 0.0 ? length(zd.xz) + step(7.0, abs(zd.y)) * 99.0 : length(zd)) - abs(ziel.w); f = mix(f, zielf.rgb, zielf.a * smoothstep(0.12, -0.05, l) * 0.32); }
}
void fragment() {
	NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
	ALBEDO = f; EMISSION = f * mix(vec3(0.76, 0.77, 0.86), vec3(0.30, 0.34, 0.60), nacht) * 0.98; ROUGHNESS = 1.0; SPECULAR = 0.0;
}
void light() { DIFFUSE_LIGHT += clamp(dot(NORMAL, LIGHT) * 0.8 + 0.2, 0.0, 1.0) * ATTENUATION * LIGHT_COLOR / PI * (LIGHT_IS_DIRECTIONAL ? sonne : 1.0); }
