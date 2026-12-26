// Soft typing glide for Ghostty
const float DURATION = 0.18; // seconds
const float STRENGTH = 0.55; // 0 = invisible, 1 = solid
const float MAX_JUMP = 2.0;  // ignore longer jumps (in cursor heights)

vec3 toLinear(vec3 c) {
    return mix(c / 12.92, pow((c + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), c));
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    fragColor = texture(iChannel0, fragCoord / iResolution.xy);

    vec4 c = iCurrentCursor;
    vec4 p = iPreviousCursor;
    float t = (iTime - iTimeCursorChange) / DURATION;

    // Only short moves on the same line
    if (t < 0.0 || t >= 1.0) return;
    if (abs(c.y - p.y) > 1.0 || abs(c.x - p.x) > c.w * MAX_JUMP) return;

    // The tail slides from the old position to the new one
    float x = mix(p.x, c.x, 1.0 - pow(1.0 - t, 3.0));
    float left = min(x, c.x);
    float right = max(x, c.x) + c.z;

    bool inTrail = fragCoord.x >= left && fragCoord.x <= right
                && fragCoord.y <= c.y && fragCoord.y >= c.y - c.w;
    bool inCursor = fragCoord.x >= c.x && fragCoord.x <= c.x + c.z;
    if (!inTrail || inCursor) return;

    fragColor.rgb = mix(fragColor.rgb, toLinear(iCurrentCursorColor.rgb), STRENGTH * (1.0 - t));
}
