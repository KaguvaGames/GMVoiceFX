// The cast of the page "One line, six voices", worked out for every point of the picture: no models, no pictures.
// scr_vf_cast sends who it is and how far the mouth is open, which it reads from the changed sound.
precision highp float;
varying vec2 v_uv;
uniform vec4 u_view;    // aspect, seconds, who (0 a man, 1 robot, 2 monster, 3 chipmunk, 4 ghost, 5 astronaut), how near
uniform vec4 u_talk;    // the mouth is open (0..1), the eyes are closed (0..1), brows up (0..1), loudness (0..1)
uniform vec4 u_head;    // the head: turned, nodded, tilted (radians), how high it hops

float hash(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float noise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
mat2 turn(float a) { float c = cos(a); float s = sin(a); return mat2(c, -s, s, c); }
float box(vec3 p, vec3 b, float r) { vec3 q = abs(p) - b + r; return length(max(q, 0.0)) + min(max(q.x, max(q.y, q.z)), 0.0) - r; }
float ball(vec3 p, vec3 r) { float k = length(p / r); return k * (k - 1.0) / max(length(p / (r * r)), 0.0001); }
float rod(vec3 p, vec3 a, vec3 b, float r) { vec3 q = p - a; vec3 d = b - a; return length(q - d * clamp(dot(q, d) / dot(d, d), 0.0, 1.0)) - r; }
float horn(vec3 p, vec3 a, vec3 b, float r1, float r2) { vec3 q = p - a; vec3 d = b - a; float h = clamp(dot(q, d) / dot(d, d), 0.0, 1.0); return (length(q - d * h) - mix(r1, r2, h)) * 0.9; }
float can(vec3 p, float r, float h) { vec2 d = vec2(length(p.xz) - r, abs(p.y) - h); return min(max(d.x, d.y), 0.0) + length(max(d, 0.0)); }
float ring(vec3 p, float r, float w) { return length(vec2(length(p.xy) - r, p.z)) - w; }
float soft(float a, float b, float k) { float h = max(k - abs(a - b), 0.0) / k; return min(a, b) - h * h * k * 0.25; }
float carve(float a, float b, float k) { return -soft(-a, b, k); }

vec2 best;
void add(float d, float m) { if (d < best.x) best = vec2(d, m); }

vec3 head_of(vec3 p) {      // from the scene to the head
    p.y -= u_head.w;
    vec3 q = p - vec3(0.0, -0.95, 0.0);
    q.xy = turn(u_head.z) * q.xy;
    q.yz = turn(u_head.y) * q.yz;
    q.xz = turn(u_head.x) * q.xz;
    return q + vec3(0.0, -0.95, 0.0);
}

// materials: 1 skin, 2 hair, 3 white of the eye, 4 inside of a mouth, 5 teeth, 6 dark, 7 metal, 8 screen, 9 light, 10 shirt, 11 fur, 12 horn, 13 cheek fur,
// 14 ghost, 15 suit, 16 rubber red, 17 black eye, 18 tongue, 19 gold, 20 acorn
void face(vec3 q, float hair) {
    float o = u_talk.x;
    float d = ball(q, vec3(0.78, 0.94, 0.80));
    d = soft(d, ball(q - vec3(0.0, -0.46 - 0.12 * o, 0.12), vec3(0.54, 0.42, 0.54)), 0.30);
    d = soft(d, ball(q - vec3(0.0, -0.10, 0.80), vec3(0.13, 0.15, 0.17)), 0.12);
    d = soft(d, ball(q - vec3(0.0, 0.02, 0.76), vec3(0.07, 0.24, 0.09)), 0.10);
    vec3 e = vec3(abs(q.x), q.yz);
    d = soft(d, ball(e - vec3(0.80, -0.02, 0.02), vec3(0.11, 0.20, 0.14)), 0.06);
    d = carve(d, ball(e - vec3(0.29, 0.15, 0.86), vec3(0.21, 0.17, 0.16)), 0.10);
    float w = 0.25 - 0.05 * o + 0.03 * u_talk.z;
    vec3 mo = q - vec3(0.0, -0.49 - 0.06 * o + 0.5 * q.x * q.x * (0.8 - o), 0.72);
    float hole = ball(mo, vec3(w, 0.022 + 0.17 * o, 0.26));
    float lips = ball(mo - vec3(0.0, 0.0, -0.02), vec3(w + 0.055, 0.075 + 0.17 * o, 0.18));
    float inner = d + 0.10;
    d = soft(d, lips, 0.07);
    d = carve(d, hole, 0.03);
    add(d, 1.0);
    if (q.z > 0.2) {
        add(max(inner, hole - 0.05), 4.0);
        add(max(box(mo - vec3(0.0, 0.03 + 0.12 * o, -0.02), vec3(w * 0.8, 0.045, 0.06), 0.03), hole - 0.02), 5.0);
        add(max(ball(mo - vec3(0.0, -0.13 * o - 0.05, -0.06), vec3(w * 0.7, 0.08, 0.16)), hole - 0.02), 18.0);
        // eyes with lids
        vec3 c = e - vec3(0.285, 0.15, 0.60);
        add(length(c) - 0.165, 3.0);
        float lid = mix(0.075, -0.17, u_talk.y);
        add(max(length(c) - 0.185, lid - c.y + 0.10 * c.z), 1.0);
        add(max(length(c) - 0.182, c.y + 0.115), 1.0);
        float b = 0.10 * u_talk.z;
        add(rod(e, vec3(0.13, 0.385 + b, 0.80), vec3(0.45, 0.40 + b * 0.6, 0.66), 0.042), 2.0);
    }
    if (hair > 0.5) {
        float n = 0.03 * sin(q.x * 13.0 + 2.0 * sin(q.z * 5.0)) + 0.02 * sin(q.z * 17.0 + q.x * 7.0);
        d = ball(q - vec3(0.02, 0.24, -0.10), vec3(0.85, 0.86, 0.84)) + n;
        d = max(d, dot(q - vec3(0.0, 0.60 + 0.06 * sin(q.x * 9.0), 0.50), vec3(0.0, -0.66, 0.75)));
        d = soft(d, ball(q - vec3(0.20, 0.96, 0.34), vec3(0.42, 0.20, 0.34)) + n, 0.16);
        add(d * 0.85, 2.0);
    }
}
void man(vec3 p, vec3 q) {
    face(q, 1.0);
    add(rod(p, vec3(0.0, -1.3, -0.05), vec3(0.0, -0.7, 0.0), 0.33), 1.0);
    float d = ball(p - vec3(0.0, -2.05, -0.1), vec3(1.35, 0.85, 0.65));
    add(soft(d, ring((p - vec3(0.0, -1.33, 0.02)).xzy, 0.36, 0.10), 0.12), 10.0);
    // headphones
    vec3 e = vec3(abs(q.x), q.yz);
    add(max(abs(length(q.xy - vec2(0.0, 0.10)) - 1.0) - 0.035, max(abs(q.z + 0.02) - 0.09, -q.y)), 6.0);
    add(can((e - vec3(0.93, 0.0, 0.0)).yxz, 0.30, 0.075) - 0.04, 16.0);
    add(can((e - vec3(1.03, 0.0, 0.0)).yxz, 0.19, 0.03) - 0.02, 7.0);
    // the microphone, with its round screen
    vec3 m = p - vec3(1.12, -0.88, 1.15);
    m.xz = turn(-0.6) * m.xz;
    m.xy = turn(0.18) * m.xy;
    add(rod(m, vec3(0.0, 0.10, 0.0), vec3(0.0, 0.30, 0.0), 0.215), 21.0);
    add(can(m - vec3(0.0, -0.27, 0.0), 0.215, 0.20) - 0.015, 7.0);
    add(can(m - vec3(0.0, -0.05, 0.0), 0.225, 0.025) - 0.01, 19.0);
    add(rod(m, vec3(0.0, -0.4, 0.0), vec3(0.15, -2.0, 0.0), 0.05), 6.0);
}
void robot(vec3 p, vec3 q) {
    vec3 e = vec3(abs(q.x), q.yz);
    float d = box(q - vec3(0.0, 0.02, 0.0), vec3(0.95, 0.78, 0.68), 0.22);
    d = carve(d, box(q - vec3(0.0, 0.04, 0.72), vec3(0.76, 0.58, 0.10), 0.10), 0.04);
    add(d, 7.0);
    add(box(q - vec3(0.0, 0.04, 0.60), vec3(0.75, 0.57, 0.06), 0.10), 8.0);
    add(can((e - vec3(0.98, 0.05, 0.0)).yxz, 0.30, 0.07) - 0.03, 22.0);
    add(can((e - vec3(1.10, 0.05, 0.0)).yxz, 0.16, 0.05) - 0.02, 9.0);
    add(horn(q, vec3(0.0, 0.76, 0.0), vec3(0.0, 0.86, 0.0), 0.20, 0.14), 22.0);
    float sway = 0.05 * sin(u_view.y * 9.0) * u_talk.w;
    add(rod(q, vec3(0.0, 0.8, 0.0), vec3(sway, 1.18, 0.0), 0.03), 7.0);
    add(length(q - vec3(sway, 1.24, 0.0)) - 0.11, 9.0);
    e = vec3(abs(q.x) - 0.80, abs(q.y - 0.02) - 0.62, q.z - 0.60);
    add(length(e) - 0.045, 19.0);
    // the neck of rings, the shoulders, a chest with lamps
    vec3 n = p - vec3(0.0, -1.0, 0.0);
    add(can(n, 0.30 + 0.05 * sin(n.y * 34.0), 0.30) * 0.7, 6.0);
    d = box(p - vec3(0.0, -2.08, -0.05), vec3(1.05, 0.78, 0.60), 0.28);
    add(d, 22.0);
    e = vec3(abs(p.x) - 1.28, p.y + 1.72, p.z + 0.05);
    add(length(e) - 0.36, 7.0);
    add(rod(e, vec3(0.05, 0.0, 0.0), vec3(0.25, -1.2, 0.1), 0.20), 6.0);
    add(box(p - vec3(0.0, -1.85, 0.52), vec3(0.62, 0.26, 0.05), 0.05), 6.0);
    vec3 l = p - vec3(0.0, -1.80, 0.58);
    l.x -= 0.26 * clamp(floor(l.x / 0.26 + 0.5), -1.0, 1.0);
    add(length(l) - 0.075, 23.0);
}
void monster(vec3 p, vec3 q) {
    float o = u_talk.x;
    float f = 0.055 * noise(vec2(atan(q.x, q.z + 0.4) * 13.0, q.y * 5.0)) + 0.03 * noise(vec2(atan(q.x, q.z + 0.4) * 31.0, q.y * 11.0));
    float d = ball(q - vec3(0.0, -0.10, -0.05), vec3(1.12, 1.02, 0.92));
    d = soft(d, ball(q - vec3(0.0, -0.62 - 0.10 * o, 0.10), vec3(1.0, 0.62, 0.85)), 0.35);
    vec3 e = vec3(abs(q.x), q.yz);
    d = soft(d, ball(e - vec3(0.42, 0.58, 0.55), vec3(0.42, 0.17, 0.30)), 0.18);
    d -= f;
    vec3 mo = q - vec3(0.0, -0.50 - 0.10 * o + 0.25 * q.x * q.x, 0.78);
    float hole = ball(mo, vec3(0.70, 0.07 + 0.32 * o, 0.42));
    float inner = d + 0.16;
    add(carve(d, hole, 0.05) * 0.8, 11.0);
    if (q.z > 0.0) {
        add(max(inner, hole - 0.06) * 0.8, 4.0);
        add(max(ball(mo - vec3(0.0, -0.22 * o - 0.08, -0.10), vec3(0.42, 0.13, 0.30)), hole - 0.02), 18.0);
        // teeth above and below
        vec3 t = mo;
        float k = clamp(floor(t.x / 0.21 + 0.5), -2.0, 2.0);
        t.x -= k * 0.21;
        float edge = (0.07 + 0.32 * o) * sqrt(max(0.0, 1.0 - k * k * 0.09));
        t.z -= 0.08 - 0.30 * mo.x * mo.x;
        add(horn(t, vec3(0.0, edge + 0.02, 0.0), vec3(0.0, edge - 0.17 - 0.05 * step(0.5, abs(k)) * step(abs(k), 1.5), 0.03), 0.085, 0.012), 5.0);
        t = mo;
        k = clamp(floor(t.x / 0.21), -2.0, 1.0);
        t.x -= (k + 0.5) * 0.21;
        t.z -= 0.08 - 0.30 * mo.x * mo.x;
        add(horn(t, vec3(0.0, -edge - 0.02, 0.0), vec3(0.0, -edge + 0.12, 0.03), 0.07, 0.012), 5.0);
        // two eyes, and a small third one
        vec3 c = e - vec3(0.36, 0.33, 0.70);
        add(length(c) - 0.225, 3.0);
        add(max(length(c) - 0.25, mix(0.06, -0.26, u_talk.y) + 0.45 * (0.1 - c.x) - c.y - 0.05), 11.0);
        c = q - vec3(0.0, 0.66, 0.78);
        add(length(c) - 0.13, 3.0);
        add(max(length(c) - 0.15, mix(0.05, -0.16, u_talk.y) - c.y), 11.0);
    }
    // horns, ears
    vec3 h = e - vec3(0.55, 0.72, 0.05);
    add(soft(horn(h, vec3(0.0), vec3(0.38, 0.32, 0.0), 0.20, 0.14), horn(h, vec3(0.38, 0.32, 0.0), vec3(0.36, 0.82, 0.10), 0.14, 0.02), 0.10) + 0.012 * sin(h.y * 40.0 + h.x * 20.0), 12.0);
    add(horn(q, vec3(0.0, 0.88, -0.1), vec3(0.0, 1.20, -0.25), 0.12, 0.02), 12.0);
    // the body, two hands with claws
    d = ball(p - vec3(0.0, -2.1, -0.25), vec3(1.65, 1.15, 0.95)) - 0.05 * noise(vec2(p.x * 9.0, p.y * 5.0));
    add(d * 0.8, 11.0);
    e = vec3(abs(p.x) - 1.38, p.y + 1.32 - 0.12 * o, p.z - 0.55);
    e.xy = turn(0.35) * e.xy;
    d = ball(e, vec3(0.30, 0.27, 0.24));
    vec3 c2 = e;
    float kk = clamp(floor(c2.x / 0.17 + 0.5), -1.0, 1.0);
    c2.x -= kk * 0.17;
    d = soft(d, rod(c2, vec3(0.0, 0.1, 0.0), vec3(kk * 0.05, 0.42 - 0.05 * abs(kk), 0.10), 0.085), 0.08);
    d = soft(d, rod(e, vec3(0.0, -0.1, 0.0), vec3(-0.1, -1.0, -0.5), 0.24), 0.15);
    add(d * 0.85, 11.0);
    add(horn(c2, vec3(kk * 0.05, 0.44 - 0.05 * abs(kk), 0.12), vec3(kk * 0.07, 0.62 - 0.05 * abs(kk), 0.22), 0.065, 0.01), 12.0);
}
void chipmunk(vec3 p, vec3 q) {
    float o = u_talk.x;
    float f = 0.025 * noise(vec2(atan(q.x, q.z + 0.3) * 24.0, q.y * 8.0));
    vec3 e = vec3(abs(q.x), q.yz);
    float d = ball(q - vec3(0.0, 0.05, 0.0), vec3(0.86, 0.82, 0.80));
    d = soft(d, ball(e - vec3(0.42, -0.34, 0.24), vec3(0.50, 0.42, 0.48)), 0.22);
    d = soft(d, ball(q - vec3(0.0, -0.18, 0.72), vec3(0.32, 0.24, 0.30)), 0.18);
    float ear = ball(e - vec3(0.58, 0.80, -0.02), vec3(0.26, 0.31, 0.12));
    ear = carve(ear, ball(e - vec3(0.58, 0.80, 0.13), vec3(0.18, 0.23, 0.12)), 0.04);
    d = soft(d, ear, 0.10) - f;
    vec3 mo = q - vec3(0.0, -0.43 - 0.07 * o, 0.84);
    float hole = ball(mo, vec3(0.17, 0.03 + 0.16 * o, 0.26));
    float inner = d + 0.09;
    add(carve(d, hole, 0.04) * 0.9, 13.0);
    if (q.z > 0.1) {
        add(max(inner, hole - 0.04), 4.0);
        add(ball(q - vec3(0.0, -0.10, 1.01), vec3(0.115, 0.08, 0.08)), 17.0);
        // the two teeth
        add(box(vec3(abs(q.x) - 0.062, q.y + 0.43, q.z - 0.935), vec3(0.056, 0.095, 0.025), 0.022), 5.0);
        vec3 c = e - vec3(0.35, 0.17, 0.60);
        add(ball(c, vec3(0.165, 0.20, 0.16)), 17.0);
        add(max(ball(c, vec3(0.19, 0.225, 0.185)), mix(0.15, -0.2, u_talk.y) - c.y), 13.0);
        // whiskers
        vec3 w = e - vec3(0.28, -0.20, 0.86);
        add(rod(w, vec3(0.0), vec3(0.62, 0.10, -0.12), 0.007), 6.0);
        add(rod(w, vec3(0.0, -0.05, 0.0), vec3(0.60, -0.07, -0.12), 0.007), 6.0);
    }
    // the body and the big tail
    d = ball(p - vec3(0.0, -1.75, -0.05), vec3(0.95, 1.05, 0.72)) - 0.02 * noise(p.xy * 14.0);
    add(d, 13.0);
    vec3 t = p - vec3(1.05, -1.1, -0.95);
    t.xy = turn(0.12 * sin(u_view.y * 2.2)) * t.xy;
    d = soft(horn(t, vec3(-0.2, -1.0, 0.0), vec3(0.45, 0.2, 0.0), 0.35, 0.55), horn(t, vec3(0.45, 0.2, 0.0), vec3(0.15, 1.35, 0.0), 0.55, 0.36), 0.3);
    d = soft(d, length(t - vec3(-0.18, 1.55, 0.05)) - 0.30, 0.25) - 0.06 * noise(vec2(t.x * 12.0, t.y * 6.0));
    add(d * 0.8, 24.0);
    // the acorn in its hands
    vec3 a = p - vec3(0.0, -1.42 + 0.05 * o, 0.92);
    add(ball(a - vec3(0.0, -0.06, 0.0), vec3(0.27, 0.34, 0.27)), 20.0);
    d = max(ball(a - vec3(0.0, 0.10, 0.0), vec3(0.33, 0.24, 0.33)) + 0.012 * sin(a.x * 44.0) * sin(a.y * 44.0), -a.y + 0.06);
    add(d, 2.0);
    add(rod(a, vec3(0.0, 0.3, 0.0), vec3(0.05, 0.45, 0.0), 0.035), 2.0);
    vec3 b = vec3(abs(p.x), p.yz);
    add(rod(b, vec3(0.75, -1.25, 0.2), vec3(0.33, -1.48, 0.95), 0.15), 13.0);
    add(ball(b - vec3(0.29, -1.46 + 0.05 * o, 1.04), vec3(0.12, 0.16, 0.12)), 13.0);
}
void ghost(vec3 p, vec3 q) {
    float o = u_talk.x;
    vec3 g = q;
    float low = max(0.0, -g.y - 0.1);
    g.x += 0.12 * low * sin(u_view.y * 1.6 + g.y * 1.7);
    float a = atan(g.x, g.z);
    float r = 0.86 + 0.20 * low + (0.05 + 0.05 * low) * smoothstep(0.0, 0.9, low) * sin(a * 9.0 + 0.8 * sin(u_view.y * 1.3 + g.y));
    float d = g.y > 0.1 ? length(g - vec3(0.0, 0.1, 0.0)) - 0.86 : length(g.xz) - r;
    d = max(d * 0.75, -g.y - 2.05 + 0.13 * sin(a * 7.0 + u_view.y * 2.0));
    vec3 e = vec3(abs(g.x), g.yz);
    float arm = horn(e, vec3(0.72, -0.62, 0.1), vec3(1.30, -0.42 + 0.14 * sin(u_view.y * 2.1 + step(0.0, g.x) * 1.5), 0.52), 0.24, 0.13);
    d = soft(d, arm, 0.25);
    vec3 c = e - vec3(0.29, 0.22, 0.82);
    float eye = ball(c, vec3(0.13, 0.03 + 0.18 * (1.0 - u_talk.y), 0.30));
    vec3 mo = g - vec3(0.0, -0.24 - 0.06 * o, 0.84);
    float hole = ball(mo, vec3(0.11 + 0.10 * o, 0.05 + 0.24 * o, 0.34));
    float cut = min(eye, hole);
    float inner = d + 0.12;
    add(carve(d, cut, 0.05) * 0.8, 14.0);
    if (g.z > 0.1) add(max(inner, cut - 0.05), 25.0);
    // a lantern in one hand
    vec3 l = p - vec3(1.42, -0.98 + 0.10 * sin(u_view.y * 2.1 + 1.5) + u_head.w, 0.72);
    l.xy = turn(0.12 * sin(u_view.y * 2.3)) * l.xy;
    add(ring(l - vec3(0.0, 0.33, 0.0), 0.13, 0.018), 6.0);
    add(horn(l, vec3(0.0, 0.17, 0.0), vec3(0.0, 0.26, 0.0), 0.20, 0.06), 6.0);
    add(can(l - vec3(0.0, -0.20, 0.0), 0.20, 0.03) - 0.01, 6.0);
    vec3 b = vec3(abs(l.x) - 0.13, l.y, abs(l.z) - 0.13);
    add(rod(b, vec3(0.0, -0.18, 0.0), vec3(0.0, 0.16, 0.0), 0.016), 6.0);
    add(ball(l - vec3(0.0, -0.02 + 0.02 * sin(u_view.y * 13.0), 0.0), vec3(0.07, 0.13, 0.07)), 9.0);
}
void astronaut(vec3 p, vec3 q) {
    face(q * 1.12, 1.0);
    best.x /= 1.12;
    vec3 e = vec3(abs(q.x), q.yz);
    // the helmet: a shell behind the face, a rim around the glass (the glass itself is in main)
    float s = length(q - vec3(0.0, 0.02, 0.0));
    float d = max(abs(s - 1.30) - 0.05, q.z - 0.28);
    add(d, 15.0);
    add(ring(q - vec3(0.0, 0.02, 0.30), 1.265, 0.075), 16.0);
    add(can((e - vec3(1.33, 0.02, -0.05)).yxz, 0.26, 0.08) - 0.04, 7.0);
    add(box(e - vec3(1.02, 0.92, 0.10), vec3(0.10, 0.09, 0.16), 0.04), 15.0);
    add(length(e - vec3(1.02, 0.92, 0.26)) - 0.075, 9.0);
    // the little microphone in front of the mouth
    add(rod(q, vec3(0.92, -0.25, 0.42), vec3(0.42, -0.62, 0.90), 0.022), 6.0);
    add(ball(q - vec3(0.36, -0.63, 0.92), vec3(0.10, 0.07, 0.07)), 6.0);
    // the suit
    add(ring((p - vec3(0.0, -1.22, 0.0)).xzy, 0.86, 0.13), 7.0);
    d = ball(p - vec3(0.0, -2.12, -0.1), vec3(1.55, 0.98, 0.85));
    add(soft(d, ball(vec3(abs(p.x) - 1.35, p.y + 2.0, p.z), vec3(0.45, 0.60, 0.45)), 0.2) + 0.012 * sin(p.y * 22.0) * smoothstep(1.0, 1.3, abs(p.x)), 15.0);
    add(box(p - vec3(0.0, -1.95, 0.72), vec3(0.52, 0.27, 0.14), 0.06), 22.0);
    vec3 l = p - vec3(0.0, -1.84, 0.87);
    l.x -= 0.24 * clamp(floor(l.x / 0.24 + 0.5), -1.0, 1.0);
    add(length(l) - 0.065, 23.0);
}
vec2 map(vec3 p) {
    best = vec2(9.0, 0.0);
    vec3 q = head_of(p);
    float w = u_view.z;
    if (w < 0.5) man(p, q);
    else if (w < 1.5) robot(p, q);
    else if (w < 2.5) monster(p, q);
    else if (w < 3.5) chipmunk(p, q);
    else if (w < 4.5) ghost(p, q);
    else astronaut(p, q);
    return best;
}
vec3 normal(vec3 p) {
    vec3 n = vec3(0.0);
    for (int i = 0; i < 4; i++) {
        float k = float(i);
        vec3 e = vec3(k == 0.0 || k == 3.0 ? 1.0 : -1.0, k > 1.5 ? 1.0 : -1.0, k == 1.0 || k == 3.0 ? 1.0 : -1.0);
        n += e * map(p + e * 0.004).x;
    }
    return normalize(n);
}
float shadow(vec3 p, vec3 l) {
    float t = 0.08;
    float k = 1.0;
    for (int i = 0; i < 20; i++) {
        float d = map(p + l * t).x;
        k = min(k, 7.0 * d / t);
        t += clamp(d, 0.06, 0.4);
        if (k < 0.02 || t > 3.5) break;
    }
    return clamp(k, 0.0, 1.0);
}
// what is behind them, out of focus. s: -1..1 across the height
vec3 spots(vec2 s, float scale, float seed, float big) {
    vec2 g = s * scale + seed;
    vec2 c = floor(g);
    float h = hash(c + seed);
    vec2 o = fract(g) - 0.5 + 0.22 * vec2(sin(h * 40.0 + u_view.y * 0.3), cos(h * 70.0 + u_view.y * 0.24));
    float r = big * (0.6 + 0.4 * h);
    return vec3(smoothstep(r, r * 0.82, length(o)) * (0.55 + 0.45 * smoothstep(r * 0.5, r, length(o))), h, hash(c + seed + 7.0));
}
vec3 behind(vec2 s) {
    float w = u_view.z;
    float t = u_view.y;
    vec3 c;
    if (w < 0.5) {              // a studio: foam on the wall, a warm lamp, the lights of a mixing desk
        vec2 g = s * 2.2 + vec2(0.2, 0.0);
        vec2 f = abs(fract(g) - 0.5);
        float k = mod(floor(g.x) + floor(g.y), 2.0) < 0.5 ? f.x : f.y;
        c = mix(vec3(0.17, 0.10, 0.12), vec3(0.36, 0.17, 0.16), smoothstep(0.1, 0.5, k)) * (1.1 - 0.35 * length(s - vec2(-0.9, 0.4)));
        c += vec3(1.0, 0.55, 0.22) * 0.55 * exp(-2.2 * length(s - vec2(-1.55, 0.75)));
        vec3 b = spots(s * vec2(1.0, 1.6), 4.0, 3.0, 0.30);
        if (s.y < -0.45) c += b.x * mix(vec3(1.0, 0.35, 0.15), vec3(0.2, 0.9, 0.5), step(0.5, b.y)) * 0.35 * (0.4 + 0.6 * step(0.4, fract(b.z + t * 0.4)));
        float on = smoothstep(0.015, 0.0, length(max(abs(s - vec2(1.25, 0.70)) - vec2(0.24, 0.04), 0.0)) - 0.06);
        c += vec3(1.0, 0.12, 0.06) * 0.35 * exp(-3.5 * length(s - vec2(1.25, 0.70)));
        c = mix(c, vec3(1.3, 0.16, 0.10), on * 0.9);
    }
    else if (w < 1.5) {         // a laboratory: panels, screens, a blue strip of light
        vec2 g = s * vec2(1.4, 1.1) + vec2(0.35, 0.5);
        vec2 f = abs(fract(g) - 0.5);
        c = mix(vec3(0.03, 0.10, 0.17), vec3(0.07, 0.22, 0.33), smoothstep(0.5, 0.42, max(f.x, f.y))) * (0.7 + 0.5 * hash(floor(g)));
        c += vec3(0.10, 0.75, 1.0) * 0.45 * exp(-14.0 * abs(s.y - 0.62));
        vec3 b = spots(s * vec2(1.0, 1.0), 3.3, 11.0, 0.26);
        c += b.x * step(0.45, b.z) * mix(vec3(0.1, 0.8, 1.0), vec3(1.0, 0.45, 0.2), step(0.8, b.y)) * (0.15 + 0.35 * step(0.3, fract(b.y * 7.0 + t * 0.5)));
    }
    else if (w < 2.5) {         // a cave with lava
        float n = noise(s * 2.6 + 3.0) * 0.6 + noise(s * 6.0) * 0.4;
        c = mix(vec3(0.05, 0.02, 0.07), vec3(0.26, 0.09, 0.16), n) * (1.2 - 0.4 * abs(s.x));
        float l = -0.42 + 0.10 * sin(s.x * 3.0 + t * 0.5) + 0.05 * sin(s.x * 7.0 - t * 0.8);
        c = mix(c, vec3(1.7, 0.50, 0.08) * (0.7 + 0.5 * noise(vec2(s.x * 4.0 + t * 0.3, s.y * 7.0 + t * 0.6))), smoothstep(l + 0.10, l - 0.12, s.y));
        c += vec3(1.0, 0.25, 0.05) * 0.40 * exp(-2.6 * abs(s.y - l));
        float d = s.y - 1.05 + 0.75 * abs(fract(s.x * 1.7 + 0.2) - 0.5) + 0.25 * hash(vec2(floor(s.x * 1.7 + 0.2), 3.0));
        c = mix(c, vec3(0.03, 0.01, 0.04), smoothstep(-0.05, 0.05, d));
        vec3 b = spots(s + vec2(0.0, -t * 0.12), 5.0, 21.0, 0.12);
        c += b.x * step(0.6, b.z) * vec3(1.6, 0.55, 0.12) * 0.8;
    }
    else if (w < 3.5) {         // a wood in the sun
        c = mix(vec3(0.10, 0.30, 0.12), vec3(0.62, 0.78, 0.32), smoothstep(-0.9, 1.0, s.y + 0.25 * noise(s * 2.0)));
        c += vec3(1.0, 0.85, 0.45) * 0.85 * exp(-1.5 * length(s - vec2(-1.1, 0.95)));
        for (int i = 0; i < 4; i++) {
            float k = float(i);
            float x = -1.75 + k * 1.12 + 0.06 * sin(s.y * 3.0 + k);
            c = mix(c, vec3(0.20, 0.13, 0.08) + 0.12 * smoothstep(0.1, -0.2, s.x - x), smoothstep(0.17 + 0.03 * k, 0.09, abs(s.x - x)) * 0.75);
        }
        vec3 b = spots(s, 2.4, 5.0, 0.42);
        c += b.x * step(0.35, b.z) * mix(vec3(0.7, 0.9, 0.25), vec3(1.0, 0.85, 0.4), b.y) * 0.20 * smoothstep(-0.6, 0.5, s.y);
    }
    else if (w < 4.5) {         // an old hall by night: a window, the moon
        c = mix(vec3(0.02, 0.03, 0.09), vec3(0.09, 0.09, 0.22), smoothstep(-1.0, 1.0, s.y)) * (0.8 + 0.4 * noise(s * vec2(3.0, 9.0)));
        vec2 a = s - vec2(-1.02, 0.18);
        float win = a.y > 0.25 ? length(a - vec2(0.0, 0.25)) - 0.46 : max(abs(a.x) - 0.46, -a.y - 0.65);
        vec3 sky = mix(vec3(0.25, 0.35, 0.80), vec3(0.08, 0.12, 0.42), smoothstep(-0.6, 0.7, a.y));
        sky = mix(sky, vec3(1.15, 1.15, 1.0), smoothstep(0.21, 0.18, length(a - vec2(0.08, 0.28))));
        sky += vec3(0.7, 0.75, 1.0) * 0.45 * exp(-4.0 * length(a - vec2(0.08, 0.28)));
        sky *= smoothstep(0.015, 0.035, abs(a.x)) * smoothstep(0.015, 0.035, abs(a.y - 0.05));
        c = mix(c, sky, smoothstep(0.03, -0.03, win));
        c += vec3(0.35, 0.45, 1.0) * 0.30 * exp(-3.0 * max(win, 0.0));
        a = s - vec2(1.45, 0.45);
        c = mix(c, vec3(0.10, 0.06, 0.09), smoothstep(0.03, -0.02, max(abs(a.x) - 0.30, abs(a.y) - 0.40)));
        c = mix(c, vec3(0.16, 0.13, 0.20) + 0.10 * smoothstep(0.17, 0.12, length(a * vec2(1.2, 1.0) - vec2(0.0, 0.08))), smoothstep(0.02, -0.02, max(abs(a.x) - 0.23, abs(a.y) - 0.33)));
    }
    else {                      // space, with the earth
        c = mix(vec3(0.01, 0.015, 0.05), vec3(0.09, 0.05, 0.17), noise(s * 1.3 + 2.0));
        vec2 g = s * 17.0;
        float h = hash(floor(g));
        c += step(0.86, h) * smoothstep(0.16, 0.0, length(fract(g) - 0.5 + 0.3 * (h - 0.93) * 6.0)) * (0.6 + 0.6 * sin(t * 2.0 + h * 90.0)) * vec3(0.9, 0.95, 1.1);
        vec2 e = s - vec2(-1.75, -0.95);
        float r = length(e);
        vec3 b = mix(vec3(0.05, 0.25, 0.75), vec3(0.12, 0.50, 0.28), smoothstep(0.48, 0.60, noise(e * 3.2 + vec2(t * 0.03, 4.0))));
        b = mix(b, vec3(1.0), smoothstep(0.55, 0.80, noise(e * vec2(3.0, 6.0) + vec2(t * 0.05, 9.0))) * 0.8) * (0.35 + 1.0 * smoothstep(-0.7, 1.0, dot(e, vec2(0.75, 0.65))));
        c = mix(c, b, smoothstep(1.265, 1.25, r));
        c += vec3(0.25, 0.60, 1.2) * 0.8 * exp(-9.0 * max(r - 1.25, 0.0)) * step(1.25, r);
    }
    return c;
}
vec3 shade(vec3 p, vec3 rd, float id, vec3 n) {
    vec3 col = vec3(0.5);
    vec3 glow = vec3(0.0);
    float shine = 0.2;
    float hard = 24.0;
    float metal = 0.0;
    float thin = 0.0;                   // light that comes through the edge: skin, fur
    vec3 q = head_of(p);
    float w = u_view.z;
    if (w > 4.5 && id < 5.5) q *= 1.12;
    if (id < 1.5) {
        col = vec3(0.86, 0.52, 0.36);
        col = mix(col, vec3(0.95, 0.38, 0.30), 0.55 * smoothstep(0.32, 0.05, length(vec3(abs(q.x) - 0.45, q.y + 0.22, q.z - 0.62))));
        vec3 mo = q - vec3(0.0, -0.49 - 0.06 * u_talk.x + 0.5 * q.x * q.x * (0.8 - u_talk.x), 0.72);
        col = mix(col, vec3(0.72, 0.22, 0.20), smoothstep(0.03, 0.0, ball(mo, vec3(0.30, 0.066 + 0.17 * u_talk.x, 0.4))) * step(0.4, q.z));
        thin = 0.35;
        shine = 0.35;
    }
    else if (id < 2.5) { col = w > 2.5 && w < 3.5 ? vec3(0.32, 0.17, 0.08) : vec3(0.16, 0.075, 0.04); shine = 0.5; }
    else if (id < 3.5) {
        col = vec3(0.92);
        shine = 1.6;
        hard = 90.0;
        vec3 c = w > 1.5 && w < 2.5 ? (q.y > 0.52 ? q - vec3(0.0, 0.66, 0.78) : vec3(abs(q.x) - 0.36, q.y - 0.33, q.z - 0.70)) : vec3(abs(q.x) - 0.285, q.y - 0.15, q.z - 0.60);
        vec3 look = normalize(vec3(-u_head.x * 0.7, u_head.y * 0.5 - 0.02, 1.0));
        if (q.x < 0.0) look.x = -look.x;
        float a = dot(normalize(c), look);
        vec3 iris = w > 1.5 && w < 2.5 ? vec3(0.95, 0.75, 0.08) : vec3(0.12, 0.42, 0.62);
        if (a > 0.86) col = iris * (0.6 + 0.6 * smoothstep(0.86, 0.96, a));
        if (a > (w > 1.5 && w < 2.5 ? 0.965 : 0.95)) col = vec3(0.01);
        if (w > 1.5 && w < 2.5 && a > 0.80) glow = iris * 0.35;
    }
    else if (id < 4.5) { col = vec3(0.22, 0.02, 0.03); shine = 0.5; }
    else if (id < 5.5) { col = w > 1.5 && w < 2.5 ? vec3(0.92, 0.85, 0.62) : vec3(0.95, 0.93, 0.88); shine = 0.9; hard = 60.0; }
    else if (id < 6.5) { col = vec3(0.035, 0.035, 0.045); shine = 0.6; hard = 40.0; }
    else if (id < 7.5) { col = vec3(0.70, 0.75, 0.82); metal = 1.0; shine = 1.2; hard = 60.0; }
    else if (id < 8.5) {
        // the robot's face: two eyes and a mouth of bars that follow the voice
        col = vec3(0.01, 0.02, 0.03);
        shine = 1.4;
        hard = 120.0;
        vec2 e = vec2(abs(q.x) - 0.32, q.y - 0.20);
        float open = 0.02 + 0.15 * (1.0 - u_talk.y);
        float eye = length(e / vec2(1.0, open / 0.17)) - 0.17;
        eye = max(eye, -(length(e - vec2(0.0, 0.0)) - 0.075) * step(0.1, open));
        eye = min(eye, length(e) - 0.045);
        float bar = floor(q.x / 0.085 + 0.5);
        float tall = 0.022 + 0.21 * u_talk.x * (0.35 + 0.65 * abs(sin(bar * 1.7 + u_view.y * 21.0))) * (1.0 - bar * bar / 42.0);
        float mouth = max(abs(q.x - bar * 0.085) - 0.028, abs(q.y + 0.24) - tall);
        if (abs(bar) > 5.5) mouth = 1.0;
        float s = min(eye, mouth);
        vec3 tone = mix(vec3(0.10, 0.95, 1.0), vec3(1.0, 0.45, 0.15), 0.8 * u_talk.w * step(mouth, eye));
        glow = tone * (1.7 * smoothstep(0.012, -0.004, s) + 0.28 * exp(-14.0 * max(s, 0.0))) * (0.85 + 0.15 * sin(q.y * 190.0));
    }
    else if (id < 9.5) { glow = w < 1.5 ? mix(vec3(0.9, 0.12, 0.08), vec3(2.4, 0.7, 0.2), u_talk.w) : (w < 4.5 ? vec3(2.6, 1.35, 0.35) : vec3(1.7, 1.7, 1.5)); }
    else if (id < 10.5) { col = vec3(0.10, 0.32, 0.46); if (abs(fract(p.y * 3.4) - 0.5) < 0.12) col = vec3(0.85, 0.80, 0.70); }
    else if (id < 11.5) {
        float f = noise(vec2(atan(q.x, q.z + 0.4) * 31.0, q.y * 11.0));
        col = mix(vec3(0.20, 0.05, 0.42), vec3(0.62, 0.22, 0.86), f * 0.7 + 0.3 * smoothstep(-1.0, 1.0, q.y));
        col = mix(col, vec3(0.20, 0.75, 0.60), 0.75 * smoothstep(0.50, 0.62, noise(q.xy * 2.7 + 7.0)) * smoothstep(0.1, -0.6, q.z * 0.7 - abs(q.x)));
        thin = 0.55;
    }
    else if (id < 12.5) { col = mix(vec3(0.85, 0.72, 0.48), vec3(0.32, 0.18, 0.12), smoothstep(0.7, 1.6, q.y) * 0.9); shine = 0.7; }
    else if (id < 13.5) {
        float f = 0.75 + 0.45 * noise(vec2(atan(q.x, q.z + 0.3) * 40.0, q.y * 13.0));
        col = vec3(0.80, 0.38, 0.13);
        vec3 cream = vec3(0.98, 0.86, 0.66);
        vec3 dark = vec3(0.20, 0.09, 0.05);
        if (q.y > -0.95) {
            col = mix(col, cream, smoothstep(0.05, -0.12, q.y + 0.10 + 0.20 * abs(q.x) - 0.25 * smoothstep(0.4, 0.8, q.z)));
            float x = abs(q.x);
            col = mix(col, cream, smoothstep(0.045, 0.02, abs(length(vec2(x - 0.35, (q.y - 0.17) * 0.9)) - 0.265)) * step(0.0, q.z));
            col = mix(col, dark, smoothstep(0.05, 0.03, abs(x - 0.07 - 0.12 * max(q.y, 0.0))) * smoothstep(0.35, 0.5, q.y));
            col = mix(col, dark, smoothstep(0.05, 0.025, abs(q.y - 0.17 - 0.25 * (x - 0.6))) * smoothstep(0.58, 0.66, x) * step(0.0, q.z));
            col = mix(col, vec3(0.95, 0.55, 0.48), smoothstep(0.20, 0.13, length((q - vec3(q.x > 0.0 ? 0.58 : -0.58, 0.80, 0.08)) * vec3(1.0, 0.8, 1.0))) * step(0.0, q.z));
        }
        else col = mix(col, cream, smoothstep(0.62, 0.45, abs(p.x)) * step(0.1, p.z));
        col *= f;
        thin = 0.5;
    }
    else if (id < 14.5) {
        col = vec3(0.62, 0.72, 0.95);
        float e = pow(1.0 - max(dot(n, -rd), 0.0), 1.6);
        glow = vec3(0.10, 0.16, 0.36) + vec3(0.35, 0.55, 1.1) * e * (0.8 + 0.6 * u_talk.w);
        shine = 0.3;
    }
    else if (id < 15.5) { col = vec3(0.86, 0.88, 0.92); shine = 0.6; if (p.y < -1.35 && abs(abs(p.x) - 1.28) < 0.07) col = vec3(0.90, 0.25, 0.10); }
    else if (id < 16.5) { col = vec3(0.85, 0.16, 0.08); shine = 0.8; hard = 50.0; }
    else if (id < 17.5) { col = vec3(0.02, 0.012, 0.01); shine = 2.6; hard = 120.0; }
    else if (id < 18.5) { col = vec3(0.85, 0.25, 0.28); shine = 0.8; }
    else if (id < 19.5) { col = vec3(1.0, 0.70, 0.25); metal = 1.0; shine = 1.2; }
    else if (id < 20.5) { col = vec3(0.72, 0.40, 0.13); shine = 1.0; hard = 50.0; }
    else if (id < 21.5) { vec3 m = p * 34.0; col = vec3(0.55, 0.58, 0.62) * (0.25 + 0.75 * smoothstep(0.1, 0.5, abs(sin(m.x + m.z * 0.6)) * abs(sin(m.y)))); metal = 0.9; shine = 1.0; }
    else if (id < 22.5) { col = w < 1.5 ? vec3(0.92, 0.42, 0.10) : vec3(0.30, 0.36, 0.46); shine = 0.9; hard = 50.0; }
    else if (id < 23.5) { float k = floor(p.x / 0.25 + 0.5); float on = 0.35 + 0.9 * step(0.35, fract(u_view.y * 0.7 + k * 0.37)); glow = (k < -0.5 ? vec3(0.2, 1.3, 0.5) : (k < 0.5 ? vec3(1.4, 0.9, 0.15) : vec3(1.5, 0.2, 0.12))) * on; }
    else if (id < 24.5) { vec3 t = p - vec3(1.05, -1.1, -0.95); col = mix(vec3(0.62, 0.28, 0.10), vec3(0.20, 0.09, 0.05), smoothstep(0.10, 0.02, abs(abs(t.x - 0.25) - 0.17))) * (0.7 + 0.5 * noise(vec2(t.x * 16.0, t.y * 7.0))); thin = 0.6; }
    else { col = vec3(0.005); glow = vec3(0.04, 0.10, 0.30) * (0.5 + u_talk.w); shine = 0.0; }

    // three lights: a warm or cold main one with a shadow, a soft one from the front, one from behind in the colour of the place
    vec3 lc = vec3(1.0, 0.86, 0.70) * 2.5;
    vec3 rc = vec3(1.0, 0.45, 0.20) * 2.2;
    vec3 fc = vec3(0.30, 0.28, 0.36);
    if (w > 0.5) { lc = vec3(0.90, 0.95, 1.0) * 2.4; rc = vec3(0.10, 0.70, 1.0) * 2.6; fc = vec3(0.20, 0.30, 0.38); }
    if (w > 1.5) { lc = vec3(1.0, 0.80, 0.72) * 2.0; rc = vec3(1.0, 0.36, 0.08) * 3.4; fc = vec3(0.26, 0.20, 0.38); }
    if (w > 2.5) { lc = vec3(1.0, 0.93, 0.75) * 2.7; rc = vec3(1.0, 0.90, 0.45) * 2.4; fc = vec3(0.30, 0.40, 0.28); }
    if (w > 3.5) { lc = vec3(0.60, 0.72, 1.0) * 1.5; rc = vec3(0.45, 0.60, 1.3) * 1.8; fc = vec3(0.12, 0.16, 0.34); }
    if (w > 4.5) { lc = vec3(1.0, 0.97, 0.92) * 2.7; rc = vec3(0.25, 0.60, 1.3) * 2.6; fc = vec3(0.24, 0.27, 0.38); }
    vec3 l = normalize(vec3(-0.62, 0.62, 0.72));
    float sh = shadow(p + n * 0.02, l);
    float dark = clamp(map(p + n * 0.14).x / 0.14, 0.0, 1.0) * 0.65 + 0.35;
    float nl = dot(n, l);
    vec3 light = lc * max(nl * (1.0 - thin * 0.4) + thin * 0.4, 0.0) * (0.10 + 0.90 * sh);
    light += fc * (0.9 + 0.5 * n.y) * dark;
    light += vec3(0.9, 0.85, 0.9) * 0.30 * max(dot(n, normalize(vec3(0.7, 0.1, 0.9))), 0.0) * dark;
    float e = 1.0 - max(dot(n, -rd), 0.0);
    vec3 b = normalize(vec3(0.75, 0.25, -0.65));
    vec3 b2 = normalize(vec3(-0.80, 0.30, -0.60));
    float edge = pow(e, 2.5) * (max(dot(n, b), 0.0) + 0.55 * max(dot(n, b2), 0.0));
    vec3 rim = rc * edge * (0.6 + thin);
    if (w > 3.5 && w < 4.5) {       // the lantern
        vec3 v = vec3(1.42, -0.98, 0.72) - p;
        float r = length(v);
        light += vec3(1.0, 0.55, 0.16) * 1.9 * max(dot(n, v / r) * 0.75 + 0.25, 0.0) / (0.35 + r * r);
    }
    if (w > 1.5 && w < 2.5) light += vec3(1.0, 0.32, 0.06) * 0.85 * max(-n.y, 0.0);
    vec3 gloss = lc * pow(max(dot(n, normalize(l - rd)), 0.0), hard) * sh;
    vec3 m = reflect(rd, n);
    vec3 round_about = mix(fc * 0.5, lc * 0.34, smoothstep(-0.2, 0.9, m.y)) + lc * 0.5 * smoothstep(0.75, 0.95, dot(m, l)) + rc * 0.22 * smoothstep(0.2, 0.9, m.x);
    vec3 c = col * light * mix(1.0, 0.30, metal) + round_about * mix(vec3(0.03 + 0.22 * pow(e, 4.0)), col, metal) * shine * dark + gloss * shine * mix(vec3(0.35), col * 0.8, metal) + rim * mix(col, vec3(1.0), 0.35) + glow;
    return c;
}
void main() {
    vec2 s = (v_uv * 2.0 - 1.0) * vec2(u_view.x, -1.0);
    vec3 ro = vec3(0.10 * sin(u_view.y * 0.35), 0.02, 6.4);
    vec3 w = normalize(vec3(0.0, -0.10, 0.0) - ro);
    vec3 u = normalize(cross(w, vec3(0.0, 1.0, 0.0)));
    vec3 v = cross(u, w);
    vec3 rd = normalize(w * u_view.w + u * s.x + v * s.y);
    vec3 col = behind(s) * (1.0 - 0.18 * dot(s, s) * 0.5);
    float t = 3.6;
    float id = 0.0;
    float edge = 9.0;
    for (int i = 0; i < 90; i++) {
        vec2 h = map(ro + rd * t);
        if (h.x < 0.0011 * t) { id = h.y; break; }
        edge = min(edge, h.x / t);
        t += h.x * 0.9;
        if (t > 9.5) break;
    }
    if (id > 0.5) {
        vec3 p = ro + rd * t;
        vec3 c = shade(p, rd, id, normal(p));
        col = id > 13.5 && id < 14.5 ? mix(col * 0.8, c, 0.80 - 0.30 * smoothstep(-0.9, -2.0, p.y)) : c;
    }
    else if (u_view.z > 3.5 && u_view.z < 4.5) col += vec3(0.25, 0.40, 0.95) * (0.5 + 0.6 * u_talk.w) * exp(-edge * 34.0) * 0.6;
    if (u_view.z > 3.5 && u_view.z < 4.5) {
        vec3 a = vec3(1.42, -0.98 + u_head.w, 0.72) - ro;
        col += vec3(1.0, 0.55, 0.18) * 0.55 * exp(-5.0 * length(a - rd * dot(a, rd)));
    }
    if (u_view.z > 4.5) {           // the glass of the helmet
        vec3 o = head_of(ro) - vec3(0.0, 0.02, 0.0);
        vec3 r = normalize(head_of(ro + rd) - head_of(ro));
        float b = dot(o, r);
        float h = b * b - dot(o, o) + 1.27 * 1.27;
        if (h > 0.0) {
            float k = -b - sqrt(h);
            vec3 g = o + r * k;
            if (g.z > 0.30 && k < t + 0.02) {
                vec3 n = g / 1.27;
                vec3 m = reflect(r, n);
                float f = 0.05 + 0.75 * pow(1.0 - max(dot(n, -r), 0.0), 3.0);
                vec3 sky = mix(vec3(0.02, 0.05, 0.14), vec3(0.20, 0.45, 0.95), smoothstep(-0.2, -0.9, m.x + m.y * 0.6)) ;
                sky += vec3(1.6) * smoothstep(0.045, 0.0, max(abs(m.x + 0.55) - 0.16, abs(m.y - 0.55) - 0.10));
                sky += vec3(0.5) * smoothstep(0.03, 0.0, max(abs(m.x + 0.30) - 0.05, abs(m.y - 0.55) - 0.10));
                col = col * (1.0 - f) * vec3(0.96, 0.98, 1.0) + sky * (f + 0.16);
            }
        }
    }
    col *= 1.12;
    col = col / (1.0 + max(max(col.r, col.g), col.b) * 0.35);
    col = pow(max(col, 0.0), vec3(0.50));
    col *= 1.0 - 0.45 * dot(v_uv - 0.5, v_uv - 0.5);
    gl_FragColor = vec4(col + (hash(v_uv * 917.0 + fract(u_view.y)) - 0.5) / 255.0, 1.0);
}
