//
//  RainbowShader.metal
//  Budget
//
//  Created by Saurabh Dhingra on 03/10/25.
//

#include <metal_stdlib>
using namespace metal;


[[ stitchable ]] half4 sinebow(float2 position, half4 color, float2 size, float time) {
    // Calculate our aspect ratio.
    half aspectRatio = size.x / size.y;

    // Calculate our coordinate in UV space, -1 to 1.
    half2 uv = half2(position / size.x) * 2.0h - 1.0h;

    // Make sure we can create the effect roughly equally no
    // matter what aspect ratio we're in.
    uv.x /= aspectRatio;

    // Calculate the overall wave movement.
    half wave = sin(uv.x + time);

    // Square that movement, and multiply by a large number
    // to make the peaks and troughs be nice and big.
    wave *= wave * 30.0h;

    // Assume a black color by default.
    half3 waveColor = half3(0.0h);

    // Create 10 lines in total.
    for (half i = 0.0h; i < 10.0h; i++) {

        half luma = abs(1.0h / (150.0h * uv.y + wave));

        // This calculates a second sine wave that's unique
        // to each line, so we get waves inside waves.
        half y = sin(uv.x * sin(time) + i * 0.2h + time);

        // This offsets each line by that second wave amount,
        // so the waves move non-uniformly.
        uv.y += 0.05h * y;

        // Our final color is based on fixed red and blue
        // values, but green fluctuates much more so that
        // the overall brightness varies more randomly.
        // The * 0.5 + 0.5 part ensures the sin() values
        // are between 0 and 1 rather than -1 and 1.
        half3 rainbow = half3(
            sin(i * 0.3h + time) * 0.5h + 0.5h,
            sin(i * 0.3h + 2.0h + sin(time * 0.3h) * 2.0h) * 0.5h + 0.5h,
            sin(i * 0.3h + 4.0h) * 0.5h + 0.5h
        );

        // Add that to the current wave color, ensuring that
        // pixels receive some brightness from all lines.
        waveColor += rainbow * luma;
    }

    // Send back the finished color, taking into account the
    // current alpha value.
    return half4(waveColor, 1.0h) * color.a;
}
