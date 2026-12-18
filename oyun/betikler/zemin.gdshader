shader_type canvas_item;
// Referans gorselin mor zemini: ic ice halkalar + bulut + yumusak isik.
// Tum olculer referans pikselleri (1344x756) cinsindendir; ortalama x=672.

uniform vec2 alan_boyutu = vec2(1344.0, 756.0);
uniform float tasarim_ofset_x = 0.0; // genis ekranda ortalamak icin

varying vec2 yerel;

void vertex() {
	yerel = VERTEX;
}

float daire(vec2 p, vec2 m, float r) {
	return length(p - m) - r;
}

float elips(vec2 p, vec2 m, vec2 r) {
	vec2 q = (p - m) / r;
	return (length(q) - 1.0) * min(r.x, r.y);
}

vec3 hex(float r, float g, float b) {
	return vec3(r, g, b) / 255.0;
}

void fragment() {
	vec2 p = yerel - vec2(tasarim_ofset_x, 0.0);
	float aa = max(fwidth(p.x), 0.75);

	// yumusak isik (referanstan en kucuk kareler ile uyduruldu)
	vec2 gq = (p - vec2(672.0, 333.7)) / vec2(291.7, 283.5);
	float g = exp(-dot(gq, gq));

	vec3 b0 = mix(hex(66.0, 34.0, 138.0), hex(262.0, 57.0, 257.0), g);
	vec3 b1 = mix(hex(83.0, 45.0, 152.0), hex(226.0, 61.0, 254.0), g);
	vec3 b2 = mix(hex(107.0, 60.0, 170.0), hex(167.0, 71.0, 213.0), g);
	vec3 b3 = mix(hex(133.0, 88.0, 183.0), hex(170.0, 90.0, 210.0), g);

	float d = length(p - vec2(672.0, 334.0));
	vec3 renk = b0;
	renk = mix(renk, b1, 1.0 - smoothstep(-aa, aa, d - 544.0));
	renk = mix(renk, b2, 1.0 - smoothstep(-aa, aa, d - 425.0));

	float bulut = min(min(elips(p, vec2(399.0, 312.0), vec2(83.0, 114.0)), daire(p, vec2(672.0, 351.0), 246.0)), daire(p, vec2(871.0, 296.0), 155.0));
	// bulutun alt govdesi (lob kenarlari arasi dolu)
	float govde = max(max(330.0 - p.x, p.x - 1012.0), 300.0 - p.y);
	bulut = min(bulut, govde);
	renk = mix(renk, b3, 1.0 - smoothstep(-aa, aa, bulut));

	// ayirici cizginin altindaki duz alan
	vec3 alt = mix(hex(90.0, 48.0, 156.0), hex(93.0, 51.0, 159.0), exp(-pow((p.x - 672.0) / 520.0, 2.0)));
	renk = mix(renk, alt, step(378.0, p.y));

	COLOR = vec4(renk, 1.0);
}
