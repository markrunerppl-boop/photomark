# RULES.md — กติกาการพัฒนาโปรเจกต์ `meitu_clone`

ทุกการแก้ไขและเพิ่มฟีเจอร์ในโปรเจกต์ `meitu_clone` ต้องปฏิบัติตามกติกาต่อไปนี้อย่างเคร่งครัด:

1. **Cross-platform 100% (iOS & Android)**
   - ต้องรองรับการทำงานทั้งบน **iOS** และ **Android** ครบ 100%
   - **ห้าม** ติดตั้งหรือใช้งาน package ที่รองรับเฉพาะ Android (เช่น ห้ามใช้ `google_mlkit_face_mesh_detection` หรือ plugin ที่ไม่มี iOS implementation)

2. **Minimum SDK / Deployment Target**
   - **iOS:** ตั้งค่า Deployment Target ขั้นต่ำเป็น **`15.5`** ใน `ios/Podfile` (`platform :ios, '15.5'`)
   - **Android:** ตั้งค่า `minSdkVersion` (`minSdk`) ขั้นต่ำเป็น **`24`** ขึ้นไปใน `android/app/build.gradle.kts` (หรือ `build.gradle`)

3. **iOS Permissions (`ios/Runner/Info.plist`)**
   - ต้องตั้งค่าคีย์สิทธิ์ให้ครบทั้ง 3 รายการ พร้อมคำอธิบายเป็น**ภาษาไทย**ที่ชัดเจน:
     - `NSPhotoLibraryUsageDescription`
     - `NSPhotoLibraryAddUsageDescription`
     - `NSCameraUsageDescription`

4. **Package Management & MCP Verification**
   - ก่อนติดตั้ง package ใหม่ทุกครั้ง ต้องใช้ **MCP** (เช่น Context7) ค้นหาเอกสารและตรวจสอบเวอร์ชันล่าสุดเสมอ
   - **ห้าม** ใช้ package ที่ deprecated หรือเลิกดูแลแล้ว
   - สำหรับการบันทึกรูปลงเครื่อง ให้ใช้ package **`gal`** เท่านั้น

5. **Static Analysis Gate**
   - ทุกครั้งที่มีการเพิ่มฟีเจอร์หรือแก้ไขโค้ด ต้องรันคำสั่ง:
     ```bash
     flutter analyze
     ```
     และต้องผ่านโดย **ไม่มี error** (0 issues) ก่อนจบงานทุกครั้ง

6. **GitHub Auto-Sync (`photomark`)**
   - ทุกครั้งที่แก้ไขหรือเพิ่มเติมโค้ด/ไฟล์ในโปรเจกต์ `meitu_clone` หลังจากตรวจสอบ `flutter analyze` ผ่านแล้ว ต้อง commit และ push ขึ้น `https://github.com/markrunerppl-boop/photomark` (branch `main`) ทุกครั้ง เพื่อให้ฝั่ง iOS ดึงโค้ดล่าสุดไป build ได้ทันที

7. **Security & Secret Hygiene (ห้ามข้อมูลลับหลุดขึ้น GitHub เด็ดขาด)**
   - **ห้าม** commit หรือใส่ API keys, tokens, passwords, `.env`, `key.properties`, `*.jks`, `*.keystore`, `*.p12`, `*.p8`, `*.pem`, `*.mobileprovision`, `GoogleService-Info.plist`, `google-services.json`, หรือ `android/local.properties` ลงใน repository เด็ดขาด
   - ต้องตรวจสอบ `git status` และไฟล์ที่กำลังจะ stage ทุกครั้งก่อน `git commit` และ `git push`

