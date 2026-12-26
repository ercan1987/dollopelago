shader_type spatial;
render_mode ambient_light_disabled, cull_back, specular_disabled;
// Weiche Knete-Landschaft. COLOR.a = Nische, UV.x = Leuchten, UV.y = Art (-1 Turbolack, 0 Erde, 1 Gras, 2 glatt, 3 gebaut, 4 Regenbogen). Die Reihenfolge zählt: am Rand laufen die Werte ineinander
uniform float nacht = 0.0;
uniform float sonne = 0.3;
uniform vec3 dunst : source_color = vec3(0.98, 0.80, 0.72);
uniform sampler2D rau : repeat_enable, filter_linear_mipmap;
uniform vec4 ziel = vec4(0.0);       // Ort und Radius des Zielrings, Radius kleiner 0: senkrecht durchgezogen
uniform vec4 zielf = vec4(0.0);      // Farbe, a: Stärke
uniform bool lose = false;      // Fahrzeug: Muster hängt am Netz, Licht und Dunst an der Welt
varying vec3 wp;
varying vec3 wn;
varying vec3 wo;
void vertex() { wp = VERTEX; wn = NORMAL; wo = VERTEX; if (lose) { wo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wp.y += 9.0; wn = mat3(MODEL_MATRIX) * NORMAL; } }
void fragment() {
	//FERN
	vec3 n = normalize(wn);
	vec3 c = COLOR.rgb;
	float art = UV.y; float weit = length(wo - CAMERA_POSITION_WORLD);
	float glatt = clamp(1.0 - abs(art - 2.0) * 1.5, 0.0, 1.0); float gebaut = clamp(1.0 - abs(art - 3.0) * 1.5, 0.0, 1.0);
	// Fingerspuren in der Knete: kleine Dellen, nur in der Nähe
	vec2 q = n.y > 0.62 ? wp.xz : vec2(wp.x + wp.z, wp.y * 1.3); float nah = smoothstep(26.0, 5.0, weit);
	float b0 = texture(rau, q * 0.085).r; float bk = (0.55 - gebaut * 0.18 - glatt * 0.45) * nah;
	vec2 bd = vec2(b0 - texture(rau, q * 0.085 + vec2(0.006, 0.0)).r, b0 - texture(rau, q * 0.085 + vec2(0.0, 0.006)).r) * 5.0 * bk;
	vec3 m = normalize(n.y > 0.62 ? n + vec3(bd.x, 0.0, bd.y) : n + vec3(bd.x * 0.7, bd.y, bd.x * 0.7));
	float w = texture(rau, wp.xz * 0.036).r * 1.2;
	// Erdschichten wie Marmorkuchen
	float s = fract(wp.y * 0.62 + w * 0.55);
	float band = smoothstep(0.0, 0.12, s) * smoothstep(0.55, 0.42, s);
	float steil = 1.0 - smoothstep(0.55, 0.85, n.y);
	float erde = (1.0 - smoothstep(0.0, 0.6, art)) * step(-0.2, art);
	c = mix(c, c * 0.84 + vec3(0.02, 0.0, 0.03), band * erde * (0.30 + 0.70 * steil));
	float gras = clamp(1.0 - abs(art - 1.0) * 1.6, 0.0, 1.0);
	float fleck = texture(rau, wp.xz * 0.011 + 0.3).r;      // große helle und satte Wiesenflecken
	vec3 wiese = c * (0.86 + 0.30 * fleck) + vec3(0.05, 0.03, -0.03) * (fleck - 0.45) * 2.0;
	c = mix(c, mix(mix(vec3(0.66, 0.42, 0.34), c, 0.25), wiese, smoothstep(0.30, 0.62, n.y + (w - 0.6) * 0.3)), gras);
	if (art > 3.5) {
		vec3 rb = 0.72 + 0.28 * cos(6.283 * (wp.y * 0.22 + (wp.x + wp.z) * 0.10) + vec3(0.0, 2.1, 4.2));
		c = mix(c, rb, clamp((art - 3.5) * 2.5, 0.0, 1.0));
	}
	if (art < -0.4) c = mix(c, mix(vec3(0.98, 0.85, 0.30), c, step(0.45, fract((wp.x + wp.z) * 0.9 - TIME * 1.4))), clamp((-0.4 - art) * 2.5, 0.0, 1.0));
	c *= (0.93 + 0.14 * b0) * mix(1.0, 0.84, smoothstep(0.72, 0.97, dot(c, vec3(0.3334))));      // helle Böden nicht ausbrennen lassen
	float naehe = smoothstep(5.75, 5.05, wp.y); c = mix(c, c * vec3(0.72, 0.70, 0.74), naehe * 0.7);
	float ao = mix(0.42, 1.0, COLOR.a);
	vec3 tag = mix(vec3(0.60, 0.47, 0.58), vec3(0.76, 0.77, 0.86), m.y * 0.5 + 0.5);
	vec3 dun = mix(vec3(0.20, 0.16, 0.34), vec3(0.30, 0.34, 0.60), m.y * 0.5 + 0.5);
	// Sonnenseite warm, Schattenseite kühl, auch ohne Schattenkarte
	float so = dot(m, vec3(0.447, 0.719, 0.532)); tag *= 1.0 + (so - 0.62) * vec3(0.34, 0.27, 0.14);
	float rand = pow(1.0 - clamp(dot(normalize(VIEW), normalize(NORMAL)), 0.0, 1.0), 3.0);
	vec3 e = c * mix(tag, dun, nacht) * ao + rand * 0.12 * mix(vec3(1.0, 0.85, 0.75), vec3(0.4, 0.5, 0.9), nacht) * ao;
	vec3 sp = reflect(-VIEW, NORMAL);
	e += glatt * (pow(clamp(sp.y * 0.6 + sp.x * 0.4 + 0.1, 0.0, 1.0), 14.0) * 0.55 + rand * 0.10);
	e = mix(e, c * mix(1.05, 1.25, nacht) + 0.06, UV.x);
	if (zielf.a > 0.0) {      // Zielring: Fläche zart, Rand kräftig mit heller Außenlinie
		vec3 zd = wo - ziel.xyz; float l = (ziel.w < 0.0 ? length(zd.xz) + step(7.0, abs(zd.y)) * 99.0 : length(zd)) - abs(ziel.w); float br = clamp(fwidth(l) * 1.6, 0.045, 0.15);
		e = mix(e, zielf.rgb, zielf.a * (smoothstep(0.0, -br, l) * 0.16 + smoothstep(br * 1.6, br * 0.6, abs(l)) * 0.65)); e = mix(e, vec3(1.0, 0.98, 0.94), zielf.a * smoothstep(br, br * 0.3, abs(l - br * 1.8)) * 0.9);
	}
	float d = smoothstep(34.0, 125.0, weit) * 0.75 + smoothstep(180.0, 330.0, weit) * 0.25;
	ALBEDO = c * ao * (1.0 - UV.x * 0.7) * (1.0 - min(1.0, d * 1.33));
	EMISSION = mix(e, dunst, d);
	ROUGHNESS = 1.0; SPECULAR = 0.0;
}
void light() {
	float d = clamp(dot(NORMAL, LIGHT) * 0.8 + 0.2, 0.0, 1.0);
	DIFFUSE_LIGHT += d * ATTENUATION * LIGHT_COLOR / PI * (LIGHT_IS_DIRECTIONAL ? sonne : 1.0);
}
