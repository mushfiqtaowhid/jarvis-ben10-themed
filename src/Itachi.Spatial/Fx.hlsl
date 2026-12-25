// JARVIS Ultimatrix Spatial Renderer (based on ITACHI MIT core).
// Ben 10 Omnitrix / Ultimatrix palette: display-referred and premultiplied for Windows DWM composition.
// Units are pixels: x right, y down, z away from the viewer. z = 0 lands exactly on the pixel grid.
// mood: x = evolution/ultimate blend (0 Omnitrix, 1 Ultimatrix), y = sweep highlight, z = albedo red overload (0 green, 1 red), w = eye distance
cbuffer F : register(b0) { row_major float4x4 vp; float4 scr; float4 mood; };
cbuffer O : register(b1) { row_major float4x4 world; float4 col, a, b, c; };
cbuffer H : register(b2) { float4 hist[24]; };                                          // the last 96 real sound levels, newest first
Texture2D tex : register(t0); Texture2D tex2 : register(t1); SamplerState lin : register(s0);
static const float PI = 3.14159265, TAU = 6.2831853;
static const float3 ICE  = float3(.91, 1.00, .93);   // crisp pale mint-white
static const float3 OMNI = float3(.10, .98, .26);    // classic Omnitrix / Ultimatrix electric green
static const float3 ULTI = float3(.36, 1.00, .10);    // Ultimate Evolution hyper-lime
static const float3 ALBD = float3(1.00, .12, .16);    // Albedo negative red overload
static const float3 VOID = float3(.004, .032, .012);  // deep emerald shadow

struct V { float3 p : POSITION; float3 n : NORMAL; float2 t : TEXCOORD; };
struct I { float4 h : SV_Position; float3 w : W; float3 n : N; float2 t : T; };
I vs(V v) { I o; float4 w = mul(float4(v.p, 1), world); o.h = mul(w, vp); o.w = w.xyz; o.n = mul(v.n, (float3x3)world); o.t = v.t; return o; }

float hash(float2 p) { p = frac(p * float2(123.34, 456.21)); p += dot(p, p + 45.32); return frac(p.x * p.y); }
float noise(float2 p) { float2 i = floor(p), f = frac(p); f = f * f * (3 - 2 * f); return lerp(lerp(hash(i), hash(i + float2(1, 0)), f.x), lerp(hash(i + float2(0, 1)), hash(i + 1), f.x), f.y); }
float ease(float t) { t = saturate(t); return t * t * (3 - 2 * t); }
float3 accent() { return lerp(OMNI, mood.z > .5 ? ALBD : ULTI, mood.x); }

// ---- Brushed obsidian-titanium gauntlet metal under two studio softboxes ----------------------------------------------
float3 env(float3 r)
{
    float up = -r.y * .5 + .5; float3 e = lerp(float3(.012, .022, .015), float3(.095, .135, .105), up * up);
    float key = smoothstep(.78, .93, dot(r, normalize(float3(-.52, -.70, -.49)))); e += key * float3(.92, 1.04, .95) * 1.25;
    float rim = smoothstep(.10, 0, abs(r.x - .62)) * smoothstep(-.7, .1, -r.y); e += rim * accent() * .42;
    float run = smoothstep(.16, 0, abs(r.x * .8 + r.y * .6 - mood.y)); e += run * float3(.9, 1, .92) * .9;
    return e;
}
float4 ps_metal(I i) : SV_Target
{
    float3 n = normalize(i.n), v = normalize(i.w - float3(scr.x * .5, scr.y * .5, -mood.w)); if (dot(n, v) > 0) n = -n;
    float grain = (noise(float2(i.t.x * 3, i.t.y * 240)) - .5) * .06 * a.w; float3 r = reflect(v, normalize(n + float3(grain, grain * .5, 0)));
    float f = .42 + .58 * pow(1 - saturate(-dot(n, v)), 4); float3 k = col.rgb * (.30 + .5 * saturate(dot(n, normalize(float3(-.4, -.75, -.5))))) + env(r) * f * a.y;
    if (b.x > 0)
    {   // the Ultimatrix visor frame: matte gunmetal obsidian catching emerald light and subtle gauntlet plate seams
        float2 q = i.w.xy; float worn = noise(q * float2(.9, .9)) * .5 + noise(q * .055) * .8 + noise(q * float2(.012, .31)) * .5; float f2 = pow(1 - saturate(-dot(n, v)), 2); float side = sign(q.x - scr.x * .5);
        float cold = pow(saturate(dot(r, normalize(float3(-.15 * side, -.80, -.58)))), 5), warm = pow(saturate(dot(r, normalize(float3(.25 * side, .74, -.62)))), 7), edgeL = pow(saturate(dot(r, normalize(float3(-.80 * side, .05, -.60)))), 4);
        k = col.rgb * (.35 + .5 * worn) + (float3(.14, .24, .18) * cold + lerp(float3(.08, .22, .11), float3(.24, .06, .06), mood.x * mood.z) * warm + accent() * .26 * edgeL) * (.35 + .75 * worn) + accent() * .06 * f2;
        float2 sx = abs(frac(q / float2(157, 211) + .13) - .5); k *= 1 - .55 * smoothstep(.0045, .002, min(sx.x, sx.y * .74));
    }
    k += accent() * a.z; float al = a.x * col.a; return float4(k * al, al);
}

// ---- Holographic Omnitrix glass: a sheet of emerald light, denser where the desktop behind is bright -------------------
// a: reveal, growth direction (0 left, 1 right, 2 down, 3 up), density, chamfer     b: w, h, thinning toward the far edge, front light     c: fill, outline
float4 ps_glass(I i) : SV_Target
{
    float2 s = b.xy, p = i.t * s; float u = a.y < .5 ? i.t.x : a.y < 1.5 ? 1 - i.t.x : a.y < 2.5 ? i.t.y : 1 - i.t.y; float len = a.y < 1.5 ? s.x : s.y;
    float2 q = abs(p - s * .5) - s * .5; float d = max(q.x, q.y); float2 far_ = a.y < .5 ? float2(s.x, s.y) : a.y < 1.5 ? float2(0, s.y) : a.y < 2.5 ? float2(s.x, s.y) : float2(s.x, 0);
    float cut = (a.w - (abs(p.x - far_.x) + abs(p.y - far_.y))) * .7071; d = max(d, cut);
    if (s.y > 60) { float2 m = s * .5 - abs(p - s * .5); d = max(max(q.x, q.y), (a.w - (m.x + m.y)) * .7071); }
    float w = max(fwidth(d), .7), in_ = smoothstep(w * .5, -w * .5, d); float front = (a.x * 1.02 - u) * len; in_ *= smoothstep(0, 1.2, front);
    float thin = lerp(1, lerp(b.z, 1, saturate((a.z - .70) / .2) * .8), ease((u - .35) / .65)); float dens = a.z * thin; float2 g = p / s;
    float3 baseTint = s.y > 60 ? float3(.003, .036, .013) : float3(.006, .072, .026);
    float3 ultiTint = mood.z > .5 ? (s.y > 60 ? float3(.052, .004, .008) : float3(.120, .008, .016)) : (s.y > 60 ? float3(.009, .062, .012) : float3(.018, .124, .022));
    float3 tint = lerp(baseTint, ultiTint, mood.x) * lerp(1.30, .80, g.y);
    float4 o = float4(tint * dens, dens); float3 li = lerp(accent(), ICE, .42);
    o.rgb += accent() * (exp(min(d, 0) / 9) * .15 + exp(min(d, 0) / 46) * .085) * saturate(len / 120);
    o = lerp(o, float4(accent() * .62, .94), c.x);
    float2 cn = s * .5 - abs(p - s * .5); float hot = s.y > 60 ? smoothstep(64, 20, cn.x + cn.y) + smoothstep(3, 0, p.y) * smoothstep(6, 0, abs(p.x - s.x * .30) - s.x * .09) * .8 + smoothstep(3, 0, s.y - p.y) * smoothstep(6, 0, abs(p.x - s.x * .74) - s.x * .07) * .8 : 0;
    float edge = smoothstep(w * 1.2, 0, abs(d + .9)) * (c.y > 0 ? c.y : s.y > 60 ? .48 + .52 * saturate(hot) : .74 * lerp(1, .62, g.y)); li *= 1 + .9 * saturate(hot); o.rgb = lerp(o.rgb, li, edge); o.a = saturate(o.a + edge * .8);
    if (b.y > 100) { float2 c2 = abs(frac(p / 9) - .5); o.rgb += li * smoothstep(.40, .50, min(c2.x, c2.y)) * .032 * lerp(1, .25, g.y); o.rgb += accent() * exp(-g.y * 6) * .055; }
    float sheen = smoothstep(.30, 0, abs(g.x * .75 + g.y * .5 - .34 - mood.y * .05)) * .038; o.rgb += li * sheen * thin;
    o.rgb += accent() * (smoothstep(34, 0, front) * .48 + smoothstep(2.5, 0, front) * 1.6) * b.w * step(0, front);
    return o * in_ * col.a;
}

// ---- Words -------------------------------------------------------------------------------------------------------------
float4 ps_text(I i) : SV_Target
{
    float2 t = i.t; float f = a.x * 1.35 - t.x; float on = saturate(f / .22); float lag = (1 - on) * (1 - on);
    if (a.z > 0) { float band = floor(t.y * 14); float k = (hash(float2(band, floor(scr.z * 24))) - .5) * a.z; t.x += k * .10; }
    float4 x = tex.SampleBias(lin, t + float2(0, lag * .10), -.6); if (a.z > 0) { x.r = tex.Sample(lin, t + float2(.006 * a.z, 0)).r; x.b = tex.Sample(lin, t - float2(.006 * a.z, 0)).b; }
    float sh = max(tex.SampleLevel(lin, t, 3.2).a, tex.SampleLevel(lin, t, 4.2).a * .9) * a.y;
    float3 warmShift = mood.z > .5 ? float3(1, .84, .82) : float3(.86, 1, .80);
    float3 hue = lerp(col.rgb, warmShift, mood.x * saturate((col.g - col.r) * 2.5));
    float4 o = x * float4(hue, 1); o.rgb += x.a * accent() * smoothstep(.16, 0, abs(f - .06)) * a.w * 1.6;
    sh = saturate(sh * 1.1); o = o + float4(VOID * sh, sh) * (1 - o.a); return o * on * col.a;
}

// ---- Pictures: slices slide together with an emerald seam --------------------------------------------------------------
float4 ps_image(I i) : SV_Target
{
    float2 t = i.t, s = b.xy; float n = a.w, k = floor(t.y * n); float on = ease((a.x * 1.6 - k / n * .6)); float side = fmod(k, 2) * 2 - 1;
    t.x += side * pow(1 - on, 3) * .35; float in_ = step(0, t.x) * step(t.x, 1) * on;
    float2 p = i.t * s; float2 q = abs(p - s * .5) - s * .5; float d = max(q.x, q.y); d = max(d, (b.z - (p.x + p.y)) * .7071); in_ *= smoothstep(.8, -.8, d);
    float3 x = tex.Sample(lin, t).rgb; float g = dot(x, float3(.30, .59, .11)); x = lerp(x, g * float3(.82, 1.18, .88), .34); x = x * a.z;
    float al = in_ * smoothstep(0, a.y, 1 - i.t.y) * col.a; float seam = smoothstep(1.2, 0, abs(frac(t.y * n) - .5 - .5) * s.y / n) * (1 - on);
    return float4(x + accent() * seam, 1) * al;
}

// ---- Precision lines and arcs ------------------------------------------------------------------------------------------
float4 ps_line(I i) : SV_Target
{
    float2 s = b.xy, p = i.t * s; float y = abs(p.y - s.y * .5), th = b.z * .5; float w = max(fwidth(p.y), .6);
    float l = smoothstep(th + w * .5, th - w * .5, y) * step(i.t.x, a.x); if (a.z > 0) l *= step(frac(p.x / a.z), .5); l *= lerp(1, 1 - i.t.x, a.w);
    float g = exp(-y * y / (s.y * s.y * .045)) * a.y * step(i.t.x, a.x) * lerp(1, 1 - i.t.x, a.w); float al = l * col.a; return float4(col.rgb * (al + g * col.a), saturate(al + g * .25 * col.a));
}
float4 ps_arc(I i) : SV_Target
{
    float2 p = (i.t - .5) * b.x; float r = length(p), th = atan2(p.x, -p.y) / TAU; float k = frac(th - a.z); if (a.w < 0) k = frac(-(th - a.z)); float sw = abs(a.w);
    float w = max(fwidth(r), .6), ring = smoothstep(a.y * .5 + w * .5, a.y * .5 - w * .5, abs(r - a.x)); float edge = w / (TAU * max(r, 1));
    float on = sw >= 1 ? 1 : smoothstep(sw + edge, sw - edge, k) * smoothstep(0, edge, k + edge * .5); if (c.x > 0) { float q = abs(frac(th * c.x) - .5) / c.x * TAU * r; on *= smoothstep(.5 + w, .5 - w * .2, (.5 / c.x * TAU * r) - q); }
    on *= lerp(1, saturate(k / max(sw, .001)), b.z); float past = sw >= 1 ? 0 : max(0, min(k - sw, 1 - k)) * TAU * r; float fall = a.y * 1.1 + 2.5; float g = exp(-(pow(r - a.x, 2) + past * past) / (fall * fall)) * b.y * (sw >= 1 ? on : lerp(1, saturate(k > sw + (1 - sw) * .5 ? 0 : k / max(sw, .001)), b.z)) * ease((abs(r - a.x) < fall * 3) ? 1 : 0); float al = ring * on * col.a; return float4(col.rgb * (al + g * col.a), saturate(al + g * .22 * col.a));
}
float4 ps_glow(I i) : SV_Target { float2 p = i.t * 2 - 1; float r = dot(p, p); float g = exp(-r * 5) * saturate(1 - r); return float4(col.rgb * g * col.a, g * col.a * a.x); }
float4 ps_disc(I i) : SV_Target { float2 p = (i.t - .5) * b.x; float r = length(p); float w = max(fwidth(r), .6); float m = smoothstep(a.x + w * .5, a.x - w * .5, r) * col.a; m *= lerp(1, smoothstep(a.x, a.x * .2, r), a.y); return float4(col.rgb * m, m); }

// ---- The Omnitrix / Ultimatrix Core ------------------------------------------------------------------------------------
// Negative SDF = raised dark metal bezel / side wedges.  Positive SDF = recessed glowing green (or Albedo red) glass.
float wrap(float x) { return x - TAU * round(x / TAU); }

struct Eye { float ang, evo, m, blur, pupil; float3 on; };

// Iconic Omnitrix hourglass: circular bezel rim + two black diamond wedges carving the central glowing hourglass.
float omnitrix(float2 e, float r, float th, Eye y)
{
    float ca = cos(y.ang), sa = sin(y.ang);
    float2 p = float2(e.x * ca + e.y * sa, -e.x * sa + e.y * ca) / .945;
    float ax = abs(p.x), ay = abs(p.y);
    // Outer bezel holding the hourglass dial
    float rim = .83 - r;
    // Two dark metallic wedges meeting near the center waist to form the hourglass
    float waist = lerp(.060, .105, saturate(y.on.x));
    float wedge = (waist + ay * .87) - ax;
    // Subtle precision inner step ring
    float d = min(rim, max(wedge, r - .85));
    return d;
}

// Ultimatrix Evolution Core: locks in 4 armored diagonal gauntlet prongs + glowing segmented evolution ring!
float ultimatrix(float2 e, float r, float th, Eye y)
{
    float d = omnitrix(e, r, th, y);
    float a4 = wrap((th + PI * .25) * 4) * .25;
    // Four bold diagonal prongs / spikes gripping the dial
    float prongWidth = lerp(.175, .022, saturate((r - .54) / .38));
    float prong = max(abs(a4) * r - prongWidth, .58 - r);
    // Narrow glowing energy channels cut down the middle of each prong
    float vent = max(abs(a4) * r - .030, abs(r - .77) - .10);
    // Evolution dial ring
    float ringCut = abs(r - .66) - .022;
    return max(min(d, prong), -min(vent, ringCut));
}

float melt(float x, float y, float m)
{
    if (m <= .001) return x; if (m >= .999) return y;
    float k = .085 * sin(m * PI) + .001, h = saturate(.5 + .5 * (y - x) / k);
    return lerp(y, x, h) - k * h * (1 - h);
}

float inkAt(float2 e, Eye y)
{
    float r = length(e) / .945, th = atan2(e.x, -e.y) - y.ang;
    return melt(omnitrix(e, r, th, y), ultimatrix(e, r, th, y), y.m);
}

float relief(float2 e, Eye y)
{
    float r = length(e), z = -.24 * (1 - r * r);
    float d = inkAt(e, y);
    // Raised machined bezel and wedges stand up proudly above the glowing glass hourglass
    z += .145 * smoothstep(.024, -.038, d) * saturate(1 - y.blur * 4);
    // Subtle central recessed dial lens
    z -= .06 * smoothstep(.32, .05, r) * (1 - y.m * .5);
    return z * .82;
}

// a: ignition, pupil, evolution(0..1), voice level    b: fibre turn, focus flash, presence, blur (radians)    c: stages, morph    col: angle, look x, look y
float4 ps_iris(I i) : SV_Target
{
    float2 p = (i.t * 2 - 1) * 1.05; float r0 = length(p), w = max(fwidth(r0), .003); if (r0 > 1 + w) discard;
    float3 N = float3(p, sqrt(saturate(1 - r0 * r0))), ray = normalize(float3(p * .16, -1));
    float sy = sin(col.g), cy = cos(col.g), sx = sin(col.b), cx = cos(col.b);
    float3 F = float3(sy * cx, sx, cy * cx), X = float3(cy, 0, -sy), Y = normalize(float3(0, 1, 0) - F * F.y); X = normalize(X - F * dot(X, F)); float3x3 to = float3x3(X, Y, F);
    float3 n = mul(to, N), v = mul(to, ray), Lw = normalize(float3(-.50, -.62, .60)), L = mul(to, Lw);
    Eye y; y.ang = col.r; y.evo = saturate(a.z); y.m = max(c.w, y.evo); y.blur = b.w; y.pupil = a.y; y.on = c.xyz;
    const float Z0 = .60, RI = .82;
    float3 ultiHue = mood.z > .5 ? ALBD : ULTI;
    float3 glow = lerp(OMNI, ultiHue, a.z), k; float lit = .32 + .68 * a.x;

    if (n.z > Z0)
    {
        float3 d = refract(v, n, 1 / 1.22); float3 q = n; float t0 = (n.z - (Z0 + .12)) / max(-d.z, .2); q += d * max(t0, 0);
        // Adaptive raymarch step count: scr.w carries quality hint (0 = full 30 steps, 1 = fast 12 steps for low-end PCs)
        int steps = scr.w > .5 ? 12 : 28;
        float dt = (.12 + .46) / steps / max(-d.z, .2); float3 last = q;
        [loop] for (int s1 = 0; s1 < steps; s1++) { if (q.z < Z0 + relief(q.xy / RI, y)) break; last = q; q += d * dt; }
        int refine = scr.w > .5 ? 2 : 5;
        [loop] for (int s2 = 0; s2 < refine; s2++) { float3 h = (last + q) * .5; if (h.z < Z0 + relief(h.xy / RI, y)) q = h; else last = h; }

        float2 e = q.xy / RI; float r = length(e), w1 = w * 1.5, dd = .006;
        float h0 = relief(e, y); float3 nn = normalize(float3(-(relief(e + float2(dd, 0), y) - h0) / (dd * RI), -(relief(e + float2(0, dd), y) - h0) / (dd * RI), 1));
        float tq = atan2(e.y, e.x) + b.x, u = saturate(r); float2 c1 = float2(cos(tq), sin(tq));
        float f1 = noise(c1 * 12 + u * 2.0 + 3), f2 = noise(c1 * 28 + u * 4.2 + 9);
        float energy = saturate(f1 * .6 + f2 * .4);
        float dif = saturate(dot(nn, L)); float3 H = normalize(L - v);

        // Glowing Omnitrix / Ultimatrix glass core under the hourglass cutout
        float3 coreDark = mood.z > .5 ? lerp(float3(.04, .30, .08), float3(.36, .01, .02), a.z) : float3(.02, .34, .08);
        float3 coreBright = lerp(float3(.22, 1.00, .36), mood.z > .5 ? float3(1.00, .14, .16) : float3(.52, 1.00, .16), a.z);
        float pulse = 1 + .42 * a.w + .22 * sin(scr.z * (2.5 + 3.5 * a.z));
        float3 glass = lerp(coreDark, coreBright, .55 + .45 * energy) * pulse;
        glass += ICE * exp(-r * r * 5.2) * (.55 + .45 * a.w + .4 * b.y) * lit;
        // Subtle hexagonal / circuit shimmer inside the dial
        float rings = smoothstep(.18, .02, abs(frac(r * 6) - .5)) * .12 * (1 - r * .5);
        glass += glow * rings;
        glass *= (.55 + .55 * dif) * lit;

        // Crisp anti-aliased raised dark metallic Omnitrix bezel & side wedges
        float ink = 0; int cnt = b.w > .004 && scr.w < .5 ? 10 : 1;
        [loop] for (int j = 0; j < cnt; j++) { Eye y1 = y; y1.ang += cnt > 1 ? ((j + .5) / cnt - .5) * b.w : 0; ink += smoothstep(w1 * .8, -w1 * .8, inkAt(e, y1)); }
        ink /= cnt;
        float sh = smoothstep(.05, -.05, inkAt(e + L.xy * .085, y)) * (1 - ink) * saturate(1 - b.w * 4);
        glass *= (1 - .58 * sh);

        // Obsidian machined titanium for the wedges & outer bezel catching glowing emerald edges
        float3 metal = float3(.018, .024, .020) + float3(.06, .08, .065) * dif * dif + ICE * pow(saturate(dot(nn, H)), 64) * .35 + glow * pow(1 - saturate(nn.z), 1.8) * .95;
        k = lerp(glass, metal, ink);

        // Outer dial seat light
        k *= lerp(1, .22, smoothstep(.93, 1.0, r));
        k += glow * exp(-pow((r - .975) / .022, 2)) * .70 * lit;
        k += lerp(glow, ICE, .35) * b.y * exp(-r * r * 3.0) * .85;
    }
    else
    {   // The Ultimatrix cuff housing around the dial: dark gunmetal with glowing green tick marks
        k = float3(.014, .026, .018) * (.5 + 1.6 * saturate(dot(n, L)));
        float la = atan2(n.x, -n.y) / TAU;
        float ln = exp(-pow((n.z - .47) / .012, 2)) + .65 * exp(-pow((n.z - .20) / .010, 2));
        float tick = smoothstep(.18, .07, abs(frac(la * 24) - .5)) * step(.28, n.z) * step(n.z, .42);
        k += glow * (ln * .60 + tick * .45) * lit;
        k += glow * .36 * exp(-(Z0 - n.z) / .07) * lit;
    }

    // Shared curved glass dome specular reflections
    float3 rf = reflect(ray, N); float fr = pow(1 - saturate(N.z), 3);
    float2 hl = float2((p.x + .36) * .88 + (p.y + .43) * -.47, (p.y + .43) * .88 + (p.x + .36) * .47);
    k += float3(.95, 1, .96) * smoothstep(1.10, .80, length(hl / float2(.200, .070))) * .90 * lit;
    float2 h2 = float2(p.x - .34, p.y - .47);
    k += lerp(float3(.55, 1, .65), mood.z > .5 ? float3(1, .60, .58) : float3(.72, 1, .45), a.z) * smoothstep(1.2, .2, length(h2 / float2(.11, .040))) * .32 * lit;
    float strip = smoothstep(.10, 0, abs(r0 - .90)) * smoothstep(.15, .85, dot(normalize(p + 1e-4), normalize(float2(.45, .89))));
    k += glow * strip * .45 * lit; k += lerp(glow, 1, .22) * fr * .78 * lit;
    float al = smoothstep(1 + w, 1 - w, r0) * col.a * saturate(.25 + a.x * 2) * b.z; return float4(k, .985) * al;
}

float4 ps_shade(I i) : SV_Target { float u = a.x < .5 ? i.t.y : a.x < 1.5 ? 1 - i.t.y : a.x < 2.5 ? i.t.x : 1 - i.t.x; float k = 1 - u; k = k * k * (3 - 2 * k) * col.a; return float4(col.rgb * k, k); }
float4 ps_visor(I i) : SV_Target { float2 p = (i.t * 2 - 1) * float2(1, .96); float d = length(p); float k = lerp(a.x, a.y, smoothstep(.22, 1.12, d)) * col.a; float3 t = col.rgb * (1 - .6 * smoothstep(.3, 1.1, d)); return float4(t * k, k); }
float4 ps_meter(I i) : SV_Target
{
    float x = i.t.x * a.y, f = abs(frac(x) - .5), w = max(fwidth(x), .001); float cell = smoothstep(.39 + w * .5, .39 - w * .5, f) * smoothstep(.5, .5 - 2 / b.y, abs(i.t.y - .5)); float lit = step(floor(x) + .5, a.x * a.y); float tip = exp(-abs(i.t.x - a.x) * 16) * lit;
    float3 k = lerp(col.rgb * .55, lerp(col.rgb, ICE, .35 + .5 * tip) * (1 + tip * .5), lit); float al = cell * lerp(.30, 1, lit) * a.z * col.a; return float4(k * al, al);
}
float4 ps_holo(I i) : SV_Target
{
    float2 fw = max(fwidth(i.t), 1e-4);
    if (a.x > .5) { float2 g = i.t * a.yz, gw = max(fwidth(g), 1e-4); float2 d = abs(frac(g - .5) - .5) / gw; float l = saturate(1.2 - min(d.x, d.y)); float2 c = abs(i.t - .5) * 2; float fade = 1 - .6 * ease(max(c.x, c.y)); float al = (l * .60 + .07) * fade * col.a; return float4(lerp(col.rgb, ICE, .15) * al, al); }
    float2 d = min(i.t, 1 - i.t) / fw; float e = saturate(1.5 - min(d.x, d.y)); float3 n = normalize(i.n); float up = saturate(-n.y), lit = .55 + .45 * abs(n.z) + .5 * up; float rise = lerp(.35, 1, i.t.y); if (up > .5) rise = 1.15;
    float scan = .86 + .14 * step(.5, frac(i.h.y * .25)); float f = a.y * rise * scan; float al = saturate(f + e * .85) * col.a; float3 k = col.rgb * f * lit + lerp(col.rgb, ICE, .50) * e * .95; return float4(k * col.a, al);
}
float4 ps_flare(I i) : SV_Target { float2 p = i.t * 2 - 1; p.y += p.x * p.x * a.y; float x = abs(p.x), th = a.x * pow(saturate(1 - x), 1.6) + .001; float g = exp(-p.y * p.y / (th * th)) * saturate(1 - x), h = exp(-p.y * p.y / (th * th * .05)) * saturate(1 - x * 1.15); float3 k = col.rgb * g * .55 + lerp(col.rgb, 1, .7) * h; return float4(k * col.a, saturate(g * .5 + h) * col.a); }
float4 ps_voice(I i) : SV_Target
{
    float2 p = (i.t - .5) * b.x; float r = length(p), th = atan2(p.x, p.y); float N = 96; float s = (th / TAU + .5) * N * 2 / 2; float id = floor(s), fr = abs(frac(s) - .5); float age = abs(id + .5 - N * .5);
    int n = (int)min(95, age * 1.9); float lv = hist[n / 4][n % 4]; float len = 1.5 + lv * a.y; float w = max(fwidth(r), .6);
    float arc = TAU * r / N; float bar = smoothstep(1.25 + w * .5, 1.25 - w * .5, fr * arc) * smoothstep(a.x - w, a.x, r) * smoothstep(a.x + len + w, a.x + len, r); float fade = 1 - age / (N * .5);
    float3 k = lerp(ICE, accent(), .25 + .6 * a.z); float al = bar * (.20 + .80 * fade) * a.w; return float4(k * al * (1 + lv * .7), al);
}

// ---- Lens: bloom and the final write -----------------------------------------------------------------------------------
struct P { float4 h : SV_Position; float2 t : T; };
P vs_full(uint i : SV_VertexID) { P o; o.t = float2(i == 1 ? 2 : 0, i == 2 ? 2 : 0); o.h = float4(o.t.x * 2 - 1, 1 - o.t.y * 2, 0, 1); return o; }
float4 ps_bright(P i) : SV_Target { float4 x = tex.Sample(lin, i.t); float m = max(x.r, max(x.g, x.b)); return float4(x.rgb * saturate((m - .70) / .5), 0); }
float4 ps_down(P i) : SV_Target { float2 d = b.xy; float4 s = tex.Sample(lin, i.t) * 4; s += tex.Sample(lin, i.t + d * float2(-1, -1)) + tex.Sample(lin, i.t + d * float2(1, -1)) + tex.Sample(lin, i.t + d * float2(-1, 1)) + tex.Sample(lin, i.t + d); return s / 8; }
float4 ps_up(P i) : SV_Target { float2 d = b.xy; float4 s = 0; [unroll] for (int y = -1; y <= 1; y++) [unroll] for (int x = -1; x <= 1; x++) s += tex.Sample(lin, i.t + d * float2(x, y)) * (2 - abs(x)) * (2 - abs(y)); return s / 16 * a.x; }
float4 ps_final(P i) : SV_Target
{
    float4 x = tex.Load(int3(i.h.xy, 0)); float3 g = tex2.Sample(lin, i.t).rgb; x.rgb += g * a.x; float3 over_ = max(x.rgb - .82, 0); x.rgb = min(x.rgb, .82) + .18 * (1 - exp(-over_ / .18));
    float dither = (hash(i.h.xy + frac(scr.z)) - .5) / 255; x.rgb += dither * step(.004, x.a); x.a = saturate(x.a); return x;
}
