# تطبيق Elroby (Flutter + Firebase)

تطبيق موسيقى عربي متكامل بواجهة **RTL** مبني بـ **Flutter 3.50** ومُجهّز للربط مع مشروع Firebase **`music-9c115`** باسم الحزمة **`com.example.musicapp`**.

## المميزات
- مشغل صوت متكامل (`just_audio` + `audio_session`): تشغيل/إيقاف، التالي/السابق، شريط التقدم، تشغيل عشوائي، تكرار (متوقف / الكل / مقطع واحد)، مشغل مصغّر ثابت وقائمة انتظار.
- **المفضلة وقوائم التشغيل**: إنشاء/حذف قوائم التشغيل وإضافة/إزالة المقاطع، مع حفظ محلي فوري ومزامنة تلقائية مع **Cloud Firestore** عند تسجيل الدخول.
- **البحث والتصفية**: البحث بالاسم أو الفنان أو الألبوم أو النوع، مع فلاتر تفاعلية حسب الفنان والألبوم.
- **الملفات الصوتية المحلية**: اختيار ملفات من الجهاز (`MP3`, `M4A`, `WAV`, `AAC`, `OGG`, `FLAC`) وتشغيلها دون إنترنت.
- **خدمات Firebase**: Cloud Firestore، Firebase Storage، Firebase Authentication (البريد الإلكتروني وكلمة المرور + الدخول كزائر)، وFirebase Analytics.
- **بدون إعلانات**: لا يحتوي التطبيق على SDK إعلانات أو وحدات إعلانية.
- **مكتبة مرنة**: بث ملفات تملك حقوقها أو ملفات بترخيص يسمح بالبث، مع تشغيل ملفات الجهاز دون اتصال.
- **وضع المعاينة الآمن**: يعمل التطبيق مباشرةً بمقاطع تجريبية حتى قبل إعداد Firebase الحقيقي.

## خطوات إكمال الربط مع Firebase (`music-9c115`)

1. **استبدال `google-services.json` (Android):**
   - افتح [Firebase Console](https://console.firebase.google.com/) ← مشروع `music-9c115` ← **Project Settings**.
   - حمّل ملف `google-services.json` الحقيقي لتطبيق الأندرويد `com.example.musicapp`.
   - للبناء على GitHub Actions، أضف محتوى الملف كـ repository secret باسم `GOOGLE_SERVICES_JSON`. سيضعه workflow تلقائياً في `android/app/google-services.json` ويتحقق من المشروع واسم الحزمة قبل البناء.

2. **إعداد Firebase للمنصات الأخرى (اختياري):**
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure --project=music-9c115
   ```
   Android يقرأ الإعدادات من `google-services.json` مباشرةً. استخدم FlutterFire
   لتوليد إعدادات iOS إذا أردت دعم iPhone لاحقاً.

3. **تفعيل الخدمات داخل Firebase Console:**
   - **Authentication**: فعّل *Email/Password* و*Anonymous*.
   - **Cloud Firestore**: أنشئ قاعدة البيانات وطبّق القواعد الموجودة في ملف `firestore.rules`. اسمح للمستخدم بتسجيل الدخول (بما فيه Anonymous) قبل قراءة مكتبة الأغاني.
   - **Storage**: فعّل الحاوية `music-9c115.firebasestorage.app` وطبّق القواعد في `storage.rules`.

4. **بنية المستند في مجموعة `songs` داخل Firestore:**
   ```json
   {
     "title": "اسم الأغنية",
     "artist": "اسم الفنان",
     "album": "اسم الألبوم",
     "genre": "موسيقى هادئة",
     "audioUrl": "https://...",
     "storagePath": "songs/track1.mp3",
     "coverUrl": "https://...",
     "durationSeconds": 240,
     "createdAt": 1735300000000
   }
   ```
   > ملاحظة: إذا تركت `audioUrl` فارغاً ووضعت `storagePath`، فسيجلب التطبيق رابط التحميل تلقائياً من Firebase Storage.

تُخزّن قوائم التطبيق تحت `users/{uid}/playlists/{playlistId}`. القاعدة المنفصلة
`/playlists/{playlistId}` مهيأة فقط للمستندات التي تحتوي `ownerId`؛ التطبيق لا
يكتب قوائم في هذا المسار.

   ارفع فقط الأغاني التي تملك حقوقها أو التي يسمح ترخيصها بالبث.    ملف `google-services.json` التجريبي الموجود في المستودع لا يفعّل الاتصال؛ عند
   عدم ضبط secret سيبني workflow نسخة معاينة محلية فقط، ولن يعمل تسجيل الدخول أو
   دليل الأغاني السحابي.

## التشغيل والتحقق

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

لبناء ملف APK:
```bash
flutter build apk --release
```
