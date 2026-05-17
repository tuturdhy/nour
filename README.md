# نور — Nour 🌟  
## جاهز للتشغيل — 3 خطوات فقط

---

## الخطوة 1 — أضف مفاتيح API

افتح الملف:
```
nour_springboot/src/main/resources/application.properties
```

واستبدل:
```properties
gemini.api.key=YOUR_GEMINI_API_KEY_HERE
youtube.api.key=YOUR_YOUTUBE_API_KEY_HERE
```

🔑 احصل على مفتاح Gemini من: https://makersuite.google.com/app/apikey  
🔑 احصل على مفتاح YouTube من: https://console.cloud.google.com → APIs → YouTube Data API v3

---

## الخطوة 2 — شغّل Backend

```bash
cd nour_springboot
mvn spring-boot:run
```

تحقق من التشغيل:
```bash
curl http://localhost:8080/api/health
# يجب أن يظهر: Nour backend is running 🌟
```

---

## الخطوة 3 — شغّل Flutter

```bash
cd nour_flutter
flutter pub get
flutter run
```

---

## ملاحظة — URL الجهاز

في `nour_flutter/lib/services/api_service.dart`، غيّر `baseUrl` حسب جهازك:

| الجهاز | URL |
|--------|-----|
| محاكي Android | `http://10.0.2.2:8080/api` ✅ (محدد بالفعل) |
| محاكي iOS | `http://localhost:8080/api` |
| جهاز حقيقي | `http://[IP-PC]:8080/api` |

---

## هيكل المشروع الكامل

```
nour_flutter/
├── lib/
│   ├── main.dart                        ← نقطة الدخول (جاهز)
│   ├── models/child_profile.dart        ← نماذج البيانات
│   ├── providers/
│   │   ├── locale_provider.dart
│   │   └── profile_provider.dart        ← حالة ملف الطفل
│   ├── services/api_service.dart        ← اتصال Backend
│   ├── screens/
│   │   ├── welcome_screen.dart          ← شاشة الترحيب
│   │   ├── profile_setup_screen.dart    ← إنشاء ملف الطفل (4 خطوات)
│   │   ├── main_layout.dart             ← التنقل الرئيسي
│   │   ├── home_dashboard_screen.dart   ← الرئيسية
│   │   ├── explore_screen.dart          ← 6 عوالم
│   │   ├── videos_screen_v2.dart        ← YouTube المفلترة
│   │   ├── ai_chat_screen_v2.dart       ← محادثة Gemini
│   │   └── bedtime_screen.dart          ← وقت النوم
│   ├── theme/
│   │   ├── app_colors.dart
│   │   └── app_theme.dart
│   ├── widgets/
│   │   ├── animated_widgets.dart
│   │   ├── vector_mascot.dart
│   │   ├── soft_card.dart
│   │   └── soft_button.dart
│   └── localization/app_localizations.dart
└── pubspec.yaml

nour_springboot/
├── pom.xml
└── src/main/java/com/nour/
    ├── NourApplication.java
    ├── config/CorsConfig.java
    ├── controller/
    │   ├── ChatController.java           ← POST /api/chat/message
    │   ├── VideoController.java          ← GET  /api/videos/search
    │   └── ProfileController.java        ← POST /api/profiles + GET /api/health
    ├── service/
    │   ├── GeminiService.java            ← Gemini 2.0 Flash
    │   └── YouTubeService.java           ← YouTube + فلترة أمان
    ├── dto/Dto.java
    └── resources/application.properties ← ← ضع مفاتيحك هنا
```
