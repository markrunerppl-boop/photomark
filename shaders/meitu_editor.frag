#version 460 core

#include <flutter/runtime_effect.glsl>

uniform vec2 uSize;
uniform float uBrightness;
uniform float uContrast;
uniform float uSaturation;
uniform float uWarmth;
uniform float uSkinSmooth;
uniform float uRosyGlow;
uniform float uVignette;
uniform float uFilterId;
uniform float uFilterIntensity;
uniform float uCompareOriginal;
uniform sampler2D uTexture;

out vec4 fragColor;

// ตรวจจับโทนสีผิวแบบเบา (Lightweight Skin-tone Mask) สำหรับเกลี่ยผิวเนียน
float skinMask(vec3 rgb) {
    float r = rgb.r;
    float g = rgb.g;
    float b = rgb.b;
    float rgDiff = r - g;
    float rbDiff = r - b;
    float mask = smoothstep(0.18, 0.40, r)
        * smoothstep(0.02, 0.16, rgDiff)
        * smoothstep(0.04, 0.22, rbDiff);
    return clamp(mask, 0.0, 1.0);
}

// Bilateral-style soft skin smoothing (9-tap cross/box approximation, SkSL-compatible)
void accumulateTap(
    vec2 uv,
    vec3 centerColor,
    vec2 offset,
    vec2 texel,
    inout vec3 sum,
    inout float totalWeight
) {
    vec2 sampleUv = clamp(uv + offset * texel, vec2(0.001), vec2(0.999));
    vec3 sampleColor = texture(uTexture, sampleUv).rgb;
    float colorDist = length(sampleColor - centerColor);
    float weight = exp(-colorDist * colorDist * 18.0);
    sum += sampleColor * weight;
    totalWeight += weight;
}

vec3 applySkinSmooth(vec2 uv, vec3 centerColor, float amount) {
    if (amount <= 0.001) {
        return centerColor;
    }
    vec2 texel = (1.0 / max(uSize, vec2(1.0))) * (1.2 + amount * 2.4);
    vec3 sum = centerColor;
    float totalWeight = 1.0;

    accumulateTap(uv, centerColor, vec2( 1.0,  0.0), texel, sum, totalWeight);
    accumulateTap(uv, centerColor, vec2(-1.0,  0.0), texel, sum, totalWeight);
    accumulateTap(uv, centerColor, vec2( 0.0,  1.0), texel, sum, totalWeight);
    accumulateTap(uv, centerColor, vec2( 0.0, -1.0), texel, sum, totalWeight);
    accumulateTap(uv, centerColor, vec2( 0.7,  0.7), texel, sum, totalWeight);
    accumulateTap(uv, centerColor, vec2(-0.7,  0.7), texel, sum, totalWeight);
    accumulateTap(uv, centerColor, vec2( 0.7, -0.7), texel, sum, totalWeight);
    accumulateTap(uv, centerColor, vec2(-0.7, -0.7), texel, sum, totalWeight);

    vec3 blurred = sum / totalWeight;
    float mask = mix(0.35, 1.0, skinMask(centerColor));
    return mix(centerColor, blurred, clamp(amount * 0.78 * mask, 0.0, 0.85));
}

// ฟิลเตอร์สไตล์ Meitu
vec3 applyFilterPreset(vec3 color, float filterId, float intensity) {
    if (filterId < 0.5 || intensity <= 0.001) {
        return color;
    }

    vec3 filtered = color;
    float luma = dot(color, vec3(0.299, 0.587, 0.114));

    if (filterId < 1.5) {
        // 1: ซากุระพาสเทล (Sakura Pastel) - สว่างอมชมพูละมุน
        filtered = mix(color, vec3(color.r * 1.06 + 0.03, color.g * 1.01 + 0.01, color.b * 1.04 + 0.03), 0.75);
        filtered = mix(vec3(luma), filtered, 0.92);
    } else if (filterId < 2.5) {
        // 2: ใสเกาหลี (Clear Peach) - ผิวใสอมส้มพีชอ่อนๆ
        filtered = vec3(color.r * 1.07 + 0.02, color.g * 1.03 + 0.015, color.b * 0.98 + 0.01);
        filtered = (filtered - 0.5) * 1.05 + 0.5;
    } else if (filterId < 3.5) {
        // 3: ฟิล์มครีม (Creamy Film) - นุ่มนวลโทนอุ่น
        filtered = vec3(color.r * 1.04 + 0.03, color.g * 1.02 + 0.02, color.b * 0.92 + 0.02);
        filtered = mix(filtered, vec3(0.98, 0.94, 0.90), 0.08);
    } else if (filterId < 4.5) {
        // 4: มินต์สดใส (Cool Mint) - โทนเย็นคลีนๆ
        filtered = vec3(color.r * 0.96, color.g * 1.03 + 0.01, color.b * 1.06 + 0.02);
    } else {
        // 5: ขาวดำนุ่มนวล (Soft Mono)
        vec3 mono = vec3(luma);
        filtered = (mono - 0.5) * 1.10 + 0.52;
    }

    return mix(color, clamp(filtered, 0.0, 1.0), clamp(intensity, 0.0, 1.0));
}

void main() {
    vec2 uv = FlutterFragCoord().xy / max(uSize, vec2(1.0));
    vec4 base = texture(uTexture, clamp(uv, vec2(0.0), vec2(1.0)));

    if (uCompareOriginal > 0.5) {
        fragColor = base;
    } else {
        vec3 color = base.rgb;

        // 1. ผิวเนียน (Skin Smoothing)
        color = applySkinSmooth(uv, color, uSkinSmooth);

        // 2. ความสว่าง (Brightness)
        color += vec3(uBrightness);

        // 3. ความคมชัด (Contrast)
        color = (color - 0.5) * uContrast + 0.5;

        // 4. อุณหภูมิสี (Warmth)
        color.r += uWarmth * 0.14;
        color.b -= uWarmth * 0.14;

        // 5. ความอิ่มสี (Saturation)
        float luma = dot(color, vec3(0.299, 0.587, 0.114));
        color = mix(vec3(luma), color, uSaturation);

        // 6. แก้มอมชมพู / ออร่าพาสเทล (Rosy Glow)
        if (uRosyGlow > 0.001) {
            float sMask = mix(0.25, 1.0, skinMask(color));
            vec3 rosyTint = vec3(1.0, 0.84, 0.90);
            color = mix(color, color * 0.88 + rosyTint * 0.18, uRosyGlow * 0.55 * sMask);
        }

        // 7. ฟิลเตอร์ (Filter Preset)
        color = applyFilterPreset(color, uFilterId, uFilterIntensity);

        // 8. ขอบภาพฟุ้ง (Vignette)
        if (uVignette > 0.001) {
            float dist = distance(uv, vec2(0.5, 0.5));
            float vig = smoothstep(0.32, 0.88, dist);
            color *= (1.0 - vig * uVignette * 0.55);
        }

        fragColor = vec4(clamp(color, 0.0, 1.0), base.a);
    }
}
