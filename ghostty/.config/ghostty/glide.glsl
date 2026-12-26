// Buttery typing for Ghostty: the cursor itself slides
const float DURATION = 0.16; // seconds
const float TRAIL = 0.25;    // trail strength: 0 = none, 1 = solid
const float MAX_JUMP = 2.0;  // ignore longer jumps (in cursor heights)

vec3 toLinear(vec3 c) {
    return mix(c / 12.92, pow((c + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), c));
}

// How much of this pixel lies between a and b (keeps edges smooth)
float cover(float px, float a, float b) {
    return clamp(min(px + 0.5, b) - max(px - 0.5, a), 0.0, 1.0);
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    fragColor = texture(iChannel0, fragCoord / iResolution.xy);

    vec4 c = iCurrentCursor;
    vec4 p = iPreviousCursor;
    float t = (iTime - iTimeCursorChange) / DURATION;

    // Only short moves on the same line
    if (t < 0.0 || t >= 1.0) return;
    if (abs(c.y - p.y) > 1.0 || abs(c.x - p.x) > c.w * MAX_JUMP) return;
    if (fragCoord.y > c.y || fragCoord.y < c.y - c.w) return;

    bool isBar = c.z < c.w * 0.25;
    bool inCursor = fragCoord.x >= c.x && fragCoord.x <= c.x + c.z;
    if (!isBar && inCursor) return;

    // The cursor leads and the tail follows a little slower
    float head = isBar ? mix(p.x, c.x, 1.0 - pow(1.0 - t, 4.0)) : c.x;
    float tail = mix(p.x, c.x, 1.0 - pow(1.0 - t, 2.0));

    // Hide the real bar with plain background, taken from the top edge of the
    // line where there are no letters, so no part of a letter is copied
    if (isBar && fragCoord.x >= c.x - 1.0 && fragCoord.x <= c.x + c.z + 1.0) {
        fragColor = texture(iChannel0, vec2(c.x - 2.5, c.y - 1.0) / iResolution.xy);
    }

    // Trail
    float trail = cover(fragCoord.x, min(head, tail), max(head, tail) + c.z);
    fragColor.rgb = mix(fragColor.rgb, toLinear(iCurrentCursorColor.rgb), trail * TRAIL * (1.0 - t));

    // Sliding cursor, in the real cursor's own color
    if (isBar) {
        vec2 mid = vec2(c.x + c.z * 0.5, c.y - c.w * 0.5);
        vec4 bar = texture(iChannel0, mid / iResolution.xy);
        fragColor = mix(fragColor, bar, cover(fragCoord.x, head, head + c.z));
    }
}
