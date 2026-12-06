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

  // แถบเครื่องมือหลัก
  static const String tabAdjust = 'ปรับแต่ง';
  static const String tabBeauty = 'บิวตี้';
  static const String tabFilter = 'ฟิลเตอร์';
  static const String tabAiTools = 'AI แต่งภาพ';

  // ปุ่มควบคุม
  static const String undo = 'ย้อนกลับ';
  static const String redo = 'ทำซ้ำ';
  static const String reset = 'รีเซ็ต';
  static const String compare = 'เปรียบเทียบ';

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
