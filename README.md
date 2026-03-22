# 📝 Hive Notes PWA — LAB10

Flutter Notes App ที่ compile เป็น Progressive Web App (PWA)

---

## 📁 โครงสร้าง

```
lib/
├── main.dart                        ← Entry point + Provider setup
├── models/
│   ├── hive_note.dart               ← Note data model
│   └── hive_category.dart           ← Category model + default data
├── providers/
│   └── hive_notes_provider.dart     ← State management (ChangeNotifier)
└── screens/
    └── hive_notes_screen.dart       ← UI หลัก
web/
└── manifest.json                    ← PWA manifest
```

---

## ✨ Features

- ✅ เพิ่ม / แก้ไข / ลบโน้ต
- ✅ ปักหมุดโน้ต
- ✅ หมวดหมู่ + แท็ก
- ✅ ค้นหา + กรองตามหมวดหมู่/แท็ก
- ✅ รองรับ PWA (ติดตั้งได้บน Browser)
- ✅ Light / Dark theme

---

## 🚀 วิธีรันและ Build PWA

### รันปกติ
```bash
flutter pub get
flutter run
```

### Build เป็น PWA
```bash
flutter build web --release --no-tree-shake-icons
```

### รัน PWA บนเครื่อง
```bash
cd build/web
python -m http.server 8000
```
แล้วเปิด browser ไปที่ **http://127.0.0.1:8000/**

---

## 📦 Dependencies

| Package | ใช้สำหรับ |
|---------|----------|
| `provider` ^6.1.1 | State Management |
