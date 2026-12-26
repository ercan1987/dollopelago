shader_type spatial;
render_mode unshaded, cull_back, blend_mix, depth_draw_opaque;
uniform float nacht = 0.0;
uniform bool lose = false;
uniform vec4 ziel = vec4(0.0);
uniform vec4 zielf = vec4(0.0);
varying vec3 wn;
varying vec3 wo;
void vertex() { wo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = lose ? mat3(MODEL_MATRIX) * NORMAL : NORMAL; }
void fragment() {
	float r = pow(1.0 - clamp(dot(normalize(VIEW), normalize(NORMAL)), 0.0, 1.0), 2.0);
	vec3 n = normalize(wn);
	float g = smoothstep(0.93, 0.98, dot(n, normalize(vec3(0.4, 0.8, 0.45)))) + smoothstep(0.05, 0.0, abs(dot(n, normalize(vec3(0.7, -0.3, 0.6))) - 0.2)) * 0.25;
	float bunt = smoothstep(0.02, 0.12, distance(COLOR.rgb, vec3(0.659, 0.902, 0.918)));      // gefärbtes Glas aus Mischungen
	ALBEDO = mix(mix(mix(vec3(0.62, 0.93, 0.95), COLOR.rgb * 0.95, bunt), vec3(1.0), r * 0.5 + g), vec3(0.35, 0.45, 0.75), nacht * 0.6);
	ALPHA = clamp(0.20 + bunt * 0.28 + r * 0.6 + g * 0.5, 0.0, 0.9);
	if (zielf.a > 0.0) { vec3 zd = wo - ziel.xyz; float l = (ziel.w < 0.0 ? length(zd.xz) + step(7.0, abs(zd.y)) * 99.0 : length(zd)) - abs(ziel.w); float br = clamp(fwidth(l) * 1.6, 0.045, 0.15); float k = zielf.a * (smoothstep(0.0, -br, l) * 0.16 + smoothstep(br * 1.6, br * 0.6, abs(l)) * 0.7); ALBEDO = mix(ALBEDO, zielf.rgb, k); ALPHA = max(ALPHA, k); }
}
