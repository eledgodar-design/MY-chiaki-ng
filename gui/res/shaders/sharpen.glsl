//!PARAM sharpness
//!DESC Sharpening strength (0 = off)
//!TYPE DYNAMIC float
//!MINIMUM 0.0
//!MAXIMUM 1.0
0.0

//!HOOK SCALED
//!BIND HOOKED
//!DESC Adaptive sharpen (after scaling)

vec4 hook() {
    vec4 c = HOOKED_texOff(vec2(0.0, 0.0));
    if (sharpness <= 0.0)
        return c;
    vec3 n = HOOKED_texOff(vec2(0.0, -1.0)).rgb;
    vec3 s = HOOKED_texOff(vec2(0.0, 1.0)).rgb;
    vec3 w = HOOKED_texOff(vec2(-1.0, 0.0)).rgb;
    vec3 e = HOOKED_texOff(vec2(1.0, 0.0)).rgb;
    vec3 lo = min(c.rgb, min(min(n, s), min(w, e)));
    vec3 hi = max(c.rgb, max(max(n, s), max(w, e)));
    // Sharpen less where local contrast is already high, to limit halos
    float contrast = max(hi.r - lo.r, max(hi.g - lo.g, hi.b - lo.b));
    float amount = sharpness * (1.0 - clamp(contrast, 0.0, 1.0));
    vec3 detail = c.rgb - (n + s + w + e) * 0.25;
    // Clamp to the neighbourhood so edges do not ring
    return vec4(clamp(c.rgb + detail * amount * 2.0, lo, hi), c.a);
}
