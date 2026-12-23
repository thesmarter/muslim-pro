# Smart Team
    muslim pro App

[![version](https://img.shields.io/badge/version-2.0.0-cyan.svg)](https://github.com//thesmarter/muslim-pro/tree/master)
[![Downloads](https://PlayBadges.pavi2410.me/badge/downloads?id=com.detatech.Azkar)](https://play.google.com/store/apps/details?id=com.detatech.Azkar)

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://flutter.dev/docs/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://flutter.dev/docs/cookbook)

For help getting started with Flutter, view our
[online documentation](https://flutter.dev/docs), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

# install
- after clone project https://github.com/thesmarter/muslim-pro.git
- open Terminal or Bash or CMD and Run ( flutter pub get . )

```mermaid
graph TD
    A[بداية التطبيق] --> B{هل يحتاج Onboarding؟}
    B -->|نعم - تثبيت جديد/تحديث| C[شاشة Onboarding]
    B -->|لا - مستخدم قديم| D[الشاشة الرئيسية]
    
    C --> C1[صفحة الترحيب]
    C --> C2[ميزات القرآن]
    C --> C3[مشغل الصوت]
    C --> C4[البحث المتقدم]
    C --> C5[التحسينات]
    
    C1 --> E[زر تخطي متاح دائماً]
    C2 --> E
    C3 --> E
    C4 --> E
    C5 --> F[زر البدء]
    
    E --> D
    F --> D
    
    D[MainAppScreen] --> G[شريط التنقل السفلي]
    
    G --> H1[الأذكار]
    G --> H2[القرآن]
    G --> H3[المفضلة]
    G --> H4[الاستماع]
    
    H1 --> I1[قائمة الأذكار]
    H2 --> I2[قسم القرآن]
    H3 --> I3[المحتوى المفضل]
    H4 --> I4[مشغل الصوت]
    
    style A fill:#2E7D32,stroke:#fff,color:#fff
    style D fill:#1565C0,stroke:#fff,color:#fff
    style G fill:#FF6F00,stroke:#fff,color:#fff
    style H1 fill:#4CAF50,stroke:#fff,color:#fff
    style H2 fill:#4CAF50,stroke:#fff,color:#fff
    style H3 fill:#4CAF50,stroke:#fff,color:#fff
    style H4 fill:#4CAF50,stroke:#fff,color:#fff
```


# Development (لن يحذف نسخة المتجر - باكدج مختلف)
flutter run --flavor dev --dart-define=FLAVOR=dev
# Production
flutter run --flavor production --dart-define=FLAVOR=production
# Build APK dev
flutter build apk --flavor dev --dart-define=FLAVOR=dev
# Build APK production
flutter build apk --flavor production --dart-define=FLAVOR=production
# Build App Bundle (لل متجر)
flutter build appbundle --flavor production --dart-define=FLAVOR=production

# Web (نسخة الويب)
# One-off setup (creates web/sqlite3.wasm + web/sqflite_sw.js for the
# sqflite_common_ffi_web factory; the files are committed):
dart run sqflite_common_ffi_web:setup
# Build release (also copies the QCF4 Mushaf page fonts from
# ../quran_library into build/web — plain `flutter build web` leaves
# the Quran reader without page fonts, see build-web.sh):
./build-web.sh
# Serve the result (any static host works, e.g.):
python3 -m http.server 8000 --directory build/web
# Or during development, after running build-web.sh once for the fonts:
flutter run -d chrome --web-port 8000
# (then copy the fonts into the dev server output if the reader
#  reports missing QCF4 fonts)
# Publish to GitHub Pages (https://thesmarter.github.io/muslim-pro/):
#   BASE_HREF=/muslim-pro/ ./build-web.sh
#   # force-push build/web contents to the gh-pages branch (orphan
#   # commit in a temp repo), then Pages rebuilds from gh-pages:/