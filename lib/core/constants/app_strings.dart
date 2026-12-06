/// ข้อความภาษาไทยทั้งหมดในแอป `meitu_clone`
abstract final class AppStrings {
  static const String appTitle = 'เหมยตู สตูดิโอ';
  static const String selectPhoto = 'เลือกรูปภาพ';
  static const String takePhoto = 'ถ่ายรูปใหม่';
  static const String changePhoto = 'เปลี่ยนรูป';
  static const String savePhoto = 'บันทึก';
  static const String savingPhoto = 'กำลังบันทึก...';
  static const String saveSuccess = 'บันทึกรูปลงคลังภาพเรียบร้อยแล้ว';
  static const String saveError = 'ไม่สามารถบันทึกรูปได้ กรุณาตรวจสอบสิทธิ์คลังภาพ';
  static const String pickError = 'ไม่สามารถเปิดรูปภาพได้ กรุณาลองใหม่อีกครั้ง';
  static const String emptyStateTitle = 'เริ่มแต่งรูปสวยสไตล์มินิมอล';
  static const String emptyStateSubtitle =
      'เลือกรูปจากคลังภาพหรือถ่ายใหม่ เพื่อปรับผิวเนียน ฟิลเตอร์ และโทนสีแบบเรียลไทม์';

  // หน้า Home สไตล์ Meitu
  static const String homeSubtitle = 'สตูดิโอแต่งรูปพาสเทล ใช้งานง่าย ครบจบในที่เดียว';
  static const String homeEditPhoto = 'แต่งรูป';
  static const String homeEditPhotoSubtitle = 'เลือกรูปจากแกลเลอรีมาปรับแสงสีและบิวตี้';
  static const String homeBeautyCamera = 'กล้องบิวตี้';
  static const String homeBeautyCameraSubtitle = 'ถ่ายภาพผิวสวยแบบเรียลไทม์';
  static const String homeAiRemoveBg = 'AI ลบพื้นหลัง';
  static const String homeAiRemoveBgSubtitle = 'ตัดพื้นหลังอัตโนมัติในคลิกเดียว';
  static const String featureComingSoon = 'ฟีเจอร์นี้กำลังพัฒนาในเฟสถัดไป';

  // แถบเครื่องมือหลัก
  static const String tabAdjust = 'ปรับแสงสี';
  static const String tabFilter = 'ฟิลเตอร์';
  static const String tabBeauty = 'บิวตี้';
  static const String tabCrop = 'ครอป';
  static const String tabStickerText = 'สติกเกอร์/ข้อความ';
  static const String tabAiTools = 'AI';

  // แผงเครื่องมือที่เตรียมไว้สำหรับเฟสถัดไป
  static const String cropPlaceholderTitle = 'ครอปและหมุนภาพ';
  static const String cropPlaceholderDesc =
      'รองรับการตัดสัดส่วน 1:1, 4:5, 16:9 และหมุนภาพในเฟสถัดไป';
  static const String stickerTextPlaceholderTitle = 'สติกเกอร์และข้อความ';
  static const String stickerTextPlaceholderDesc =
      'เพิ่มสติกเกอร์พาสเทลและฟอนต์ภาษาไทยน่ารักๆ ในเฟสถัดไป';

  // ปุ่มควบคุม
  static const String back = 'กลับหน้าหลัก';
  static const String undo = 'ย้อนกลับ';
  static const String redo = 'ทำซ้ำ';
  static const String reset = 'รีเซ็ต';
  static const String compare = 'ต้นฉบับ';

  // พารามิเตอร์ปรับแต่ง
  static const String brightness = 'ความสว่าง';
  static const String contrast = 'ความคมชัด';
  static const String saturation = 'ความอิ่มสี';
  static const String warmth = 'โทนอุ่น';
  static const String vignette = 'ขอบภาพฟุ้ง';
  static const String filterIntensity = 'ความเข้มฟิลเตอร์';

  // พารามิเตอร์บิวตี้
  static const String skinSmooth = 'ผิวเนียน';
  static const String rosyGlow = 'แก้มอมชมพู';
  static const String beautyNatural = 'ใสธรรมชาติ';
  static const String beautySweet = 'หวานพาสเทล';
  static const String beautyAura = 'ออร่าเกาหลี';

  // พรีเซ็ตฟิลเตอร์
  static const String filterOriginal = 'ต้นฉบับ';
  static const String filterSakura = 'ซากุระ';
  static const String filterPeach = 'พีชใส';
  static const String filterCream = 'ฟิล์มครีม';
  static const String filterMint = 'มินต์คลีน';
  static const String filterMono = 'ขาวดำนุ่ม';

  // หมวด AI แต่งภาพ (Cross-platform iOS & Android)
  static const String aiEnhance = 'เพิ่มความคมชัด AI';
  static const String aiEnhanceDesc = 'ปรับแสงสีและรายละเอียดอัตโนมัติในคลิกเดียว';
  static const String aiPortrait = 'พอร์ตเทรตออร่า';
  static const String aiPortraitDesc = 'ปรับผิวเนียนและโทนสว่างอัตโนมัติสไตล์สตูดิโอ';
  static const String aiRemoveBg = 'ลบพื้นหลัง AI';
  static const String aiRemoveBgDesc = 'เตรียมรองรับโมเดล Cross-platform (iOS & Android)';
  static const String aiApplied = 'ใช้เอฟเฟกต์ AI เรียบร้อยแล้ว';
  static const String aiComingSoon = 'ฟีเจอร์นี้กำลังเชื่อมต่อโมเดล Cross-platform';
}
