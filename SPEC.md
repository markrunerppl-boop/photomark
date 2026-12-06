# SPEC.md — `meitu_clone` (แอปแต่งรูปสไตล์ Meitu)

## 1. ภาพรวมโปรเจกต์
- **ชื่อโปรเจกต์:** `meitu_clone`
- **เป้าหมาย:** แอปแต่งรูปสไตล์ Meitu ที่เน้นใช้งานจริงบน **iOS** (Impeller/Metal) และพัฒนา/ทดสอบได้ลื่นไหลบน **Android Emulator**
- **ภาษาในแอป:** ภาษาไทยทั้งหมด
- **สไตล์ UI:** โทนสีขาว–ชมพูพาสเทล มินิมอล รองรับ `SafeArea`, มุมโค้งหน้าจอ และ Dynamic Island / Home Indicator ของ iPhone

---

## 2. สถาปัตยกรรม (Feature-first Clean Architecture)
```text
meitu_clone/
├── SPEC.md
├── RULES.md
├── pubspec.yaml
├── analysis_options.yaml
├── shaders/
│   └── meitu_editor.frag              # GLSL Fragment Shader (Impeller/Metal & Vulkan/GLES)
├── ios/
│   ├── Podfile                        # platform :ios, '15.5'
│   └── Runner/
│       └── Info.plist                 # สิทธิ์คลังรูปภาพและกล้องภาษาไทย
├── android/
│   └── app/
│       ├── build.gradle.kts           # minSdk = 24
│       └── src/main/
│           └── AndroidManifest.xml    # สิทธิ์สำหรับ gal (API <= 29)
├── lib/
│   ├── main.dart                      # ProviderScope + MeituCloneApp
│   ├── core/
│   │   ├── constants/
│   │   │   └── app_strings.dart       # ข้อความภาษาไทยทั้งหมดในแอป
│   │   ├── shader/
│   │   │   └── shader_service.dart    # โหลด FragmentProgram + Export full-res PNG
│   │   ├── theme/
│   │   │   └── app_theme.dart         # ธีมขาว-ชมพูพาสเทล (Material 3)
│   │   └── widgets/
│   │       └── safe_scaffold.dart     # รองรับ SafeArea / Dynamic Island
│   └── features/
│       ├── editor/
│       │   ├── domain/
│       │   │   ├── edit_state.dart    # Immutable EditState + History (Undo/Redo)
│       │   │   └── filter_preset.dart # พรีเซ็ตฟิลเตอร์สไตล์ Meitu
│       │   ├── data/
│       │   │   └── media_repository.dart # image_picker + gal
│       │   └── presentation/
│       │       ├── providers/
│       │       │   └── editor_controller.dart # Riverpod NotifierProvider
│       │       ├── widgets/
│       │       │   ├── adjustment_panel.dart
│       │       │   ├── filter_strip.dart
│       │       │   └── shader_preview_canvas.dart
│       │       └── screens/
│       │           └── editor_screen.dart
│       ├── beauty/
│       │   ├── domain/
│       │   │   └── beauty_preset.dart
│       │   └── presentation/
│       │       └── beauty_panel.dart
│       └── ai_tools/
│           ├── domain/
│           │   └── ai_tool_item.dart
│           └── presentation/
│               └── ai_tools_panel.dart
└── test/
    └── edit_state_test.dart
```

---

## 3. State Management (`flutter_riverpod`)
- ใช้ `ProviderScope` ที่ root (`lib/main.dart`)
- ใช้ `NotifierProvider<EditorController, EditorSessionState>` สำหรับจัดการสถานะทั้งหมดของห้องแต่งภาพ
- การแต่งรูปเป็นแบบ **Non-destructive Editing**:
  - ภาพต้นฉบับ (`ui.Image`) ไม่ถูกแก้ไขโดยตรง
  - พารามิเตอร์ทั้งหมดถูกเก็บใน `EditState` (Immutable)
  - รองรับ Undo / Redo Stack และปุ่มกดค้าง "เปรียบเทียบ" (Before/After)

### โครงสร้างพารามิเตอร์ใน `EditState`
| พารามิเตอร์ | ชนิด | ช่วงค่า | ค่าเริ่มต้น | ความหมาย |
| :--- | :--- | :---: | :---: | :--- |
| `brightness` | `double` | `-0.5` ถึง `0.5` | `0.0` | ความสว่าง |
| `contrast` | `double` | `0.5` ถึง `1.5` | `1.0` | ความคมชัด |
| `saturation` | `double` | `0.0` ถึง `2.0` | `1.0` | ความอิ่มสี |
| `warmth` | `double` | `-0.5` ถึง `0.5` | `0.0` | อุณหภูมิสี (โทนอุ่น/เย็น) |
| `skinSmooth` | `double` | `0.0` ถึง `1.0` | `0.0` | ผิวเนียน (Soft-glow bilateral approximation) |
| `rosyGlow` | `double` | `0.0` ถึง `1.0` | `0.0` | แก้มอมชมพู / ออร่าพาสเทล |
| `vignette` | `double` | `0.0` ถึง `1.0` | `0.0` | ขอบภาพฟุ้ง |
| `filterId` | `int` | `0` ถึง `5` | `0` | รหัสฟิลเตอร์ (`0` = ต้นฉบับ) |
| `filterIntensity` | `double` | `0.0` ถึง `1.0` | `0.8` | ความเข้มฟิลเตอร์ |

---

## 4. Image Pipeline (GLSL Fragment Shader)
- ไฟล์: `shaders/meitu_editor.frag` (`#version 460 core`, `#include <flutter/runtime_effect.glsl>`)
- **Uniform Layout (Float indices):**
  - `0..1`: `uSize` (`vec2`)
  - `2`: `uBrightness`
  - `3`: `uContrast`
  - `4`: `uSaturation`
  - `5`: `uWarmth`
  - `6`: `uSkinSmooth`
  - `7`: `uRosyGlow`
  - `8`: `uVignette`
  - `9`: `uFilterId`
  - `10`: `uFilterIntensity`
  - `11`: `uCompareOriginal` (`0.0` = แสดงผลที่แต่ง, `1.0` = แสดงภาพต้นฉบับ)
  - `sampler2D uTexture` (Image sampler index `0`)
- **การ Export ภาพความละเอียดเต็ม:**
  - เรนเดอร์ `ui.Image` ผ่าน `FragmentShader` ลงบน `ui.PictureRecorder` ตามขนาดจริงของภาพต้นฉบับ
  - แปลงเป็น `ByteData` (`ui.ImageByteFormat.png`) แล้วบันทึกผ่าน `Gal.putImageBytes(...)`

---

## 5. Design System (ขาว–ชมพูพาสเทล มินิมอล)
- **พื้นหลังหลัก:** `#FFF9FB` (Blush White)
- **พื้นผิวการ์ด/แผงเครื่องมือ:** `#FFFFFF` (Pure White)
- **พื้นผิวปุ่มรอง / Pill:** `#FFF0F5` (Soft Pastel Pink)
- **สีหลัก (Primary Accent):** `#FF7AA2` (Meitu Pastel Rose)
- **สีรอง (Secondary Accent):** `#FFB3C9`
- **สีตัวอักษรหลัก:** `#2D232E`
- **สีตัวอักษรรอง:** `#8C7A84`
- **SafeArea:** ใช้ `SafeScaffold` จัดการระยะขอบบน/ล่างให้พ้น Dynamic Island และ Home Indicator บน iPhone ทุกรุ่น
