# سبحة — تطبيق Flutter

تطبيق أذكار وعدّاد تسبيح، مكتوب بـ Flutter و Dart على **Clean Architecture**، بنفس شكل السبحة والصوت اللي في نسخة الويب (`hapashy/sebha`). التطبيق بيفتح على أقسام: أذكار الصباح، أذكار المساء، وتسبيح اللي هو العدّاد.

كل صوت في التطبيق مقطوع من تسجيل واحد بصوت صاحب التطبيق. لا يوجد أي تحويل نص إلى كلام (TTS) في المشروع.

---

## التشغيل

```bash
flutter pub get
flutter run
```

المشروع يعمل على Android و iOS من نفس الكود. الشاشة عمودية، والواجهة عربية من اليمين لليسار.

### نسخة إصدار

```bash
flutter build apk --release        # Android
flutter build appbundle --release  # Android (Google Play)
flutter build ios --release        # iOS (يحتاج Xcode على macOS)
```

الـ APK اللي بيتنشر بيتعمله build على GitHub Actions (`.github/workflows/android.yml`) على تاج `v*`، لأن الجهاز اللي المشروع اتكتب عليه ما يكفيش لـ release build. الـ workflow بيشغّل `flutter analyze` و`flutter test` قبل الـ build، وبيرفع الـ APK كـ artifact، وبيحطه على الـ release لو كان تاج. الـ workflow محتاج `permissions: contents: write` عشان يقدر يحط الـ APK على الـ release.

### الفحص والاختبارات

```bash
flutter analyze   # لازم يطلع No issues found!
flutter test      # اختبارات الـ domain والـ data والواجهة
```

في اختبارات صور (goldens) للسبحة وللقائمة وللكارت ولشاشة التخصيص، متخطّاة في التشغيل العادي لأن الصورة تختلف من جهاز لجهاز:

```bash
SEBHA_GOLDENS=1 flutter test --update-goldens test/golden
```

الصور بتتكتب في `test/golden/goldens/`، واللي بيتنشر في `docs/screenshots/` بيتنسخ منهم.

---

## ما يفعله التطبيق

- **أقسام**: «أذكار الصباح» و«أذكار المساء» (٢٤ و٢٨ بندًا من «حصن المسلم»)، وكل بند بيتعدّ بعدده المكتوب، ولما يخلص القسم بيمشي للي بعده لوحده. مكانك في كل قسم بيتحفظ، و«السابق» و«التالي» بيتنقلوا من غير عدّ.
- **التيجان السبعة**: قسم رابع، سبع تيجان (الذكر والتسبيح والدعاء والاستغفار والتحصين وتفريج الكرب وراحة البال)، كل تاج بنصه ومرجعه وعدده، والتاج بيتلبس قدامك على الشاشة.
- **تذكيرات**: تذكير الصباح وتذكير المساء، كل واحد بوقته وبالقسم اللي يفتحه، وبيتطلب إذن الإشعارات من الجهاز.
- **33 و 99 و 100 ومفتوح**: نفس أهداف الويب، والتبديل لهدف جديد والعدّاد شغّال يبدأ الذكر من جديد (وزي الويب فيه «تراجع»).
- **ضغطة = خرزة**: كل ضغطة تزيد العداد، تهزّ الجهاز هزة خفيفة، وتشغّل تسجيل الذكر بصوت صاحبه.
- **الخرز**: ثمانية أحجار بدرجات دافئة غامقة، والحجر اللي بيتعدّ دهب دايمًا، والخيط دهب لحد ما وصلت. الخرز مرسوم بـ `CustomPainter` مش بأي ويدجت جاهزة.
- **اختيار الذكر**: كل الأذكار اللي في القائمة، ولكل ذكر عدّاده المستقل.
- **تخصيص الأذكار**: تضيف ذكر من عندك، تعدّل الاسم والعدد، تحذف، وترتّب القائمة كلها بالسحب — السبع الأصلية معاهم. وفيه «الأصل» اللي يرجّعهم زي ما كانوا من غير ما يلمس العدد اللي بتحسبه.
- **الصوت**: زر كتم، والاختيار محفوظ. الذكر اللي تضيفه بنفسك من غير صوت، لأن مفيش تسجيل ليه ومش بنعمل TTS.
- **الحفظ**: العدد والذكر المختار والكتم وقائمة الأذكار وترتيبها وأعدادها بيتحفظوا ويعودوا زي ما هما بعد ما تقفل التطبيق وتفتحه.
- **كارت الإتمام**: يظهر عند الوصول للهدف، وفيه ثواب الصلاة على النبي (× 10) ونص الحديث.
- **عدّ مفتوح**: كل 33 تسبيحة تهزّ الجهاز هزتين، من غير كارت.

---

## خريطة المشروع

```
lib/
├── main.dart                     نقطة التشغيل: تجميع الحاجيات (composition root)
├── app.dart                      MaterialApp، اللغة، الاتجاه RTL، الثيم
│
├── core/                         ما يخص التطبيق كله، ولا يعرف شيئًا عن السبحة
│   ├── constants/app_strings.dart    كل نص عربي في مكان واحد
│   ├── theme/app_colors.dart         نفس ألوان نسخة الويب
│   ├── theme/app_theme.dart          الثيم والخطوط (Cairo و Amiri)
│   ├── storage/key_value_store.dart  منفذ التخزين + نسخة SharedPreferences ونسخة في الذاكرة
│   ├── audio/dhikr_audio.dart        تشغيل التسجيلات (audioplayers) + نسخة صامتة للاختبارات
│   └── haptics/haptics.dart          الهزّات + نسخة بدون هزّ للاختبارات
│
├── features/sections/          أقسام الأذكار: قراءة الملفات وعدّ كل بند
│   ├── domain/                 adhkar_item (بند بعدده ومرجعه)، adhkar_category،
│   │                           session_progress (مكانك في القسم)، والـ usecases:
│   │                           tap_session، move_session، reset_session
│   ├── data/                   قراءة `assets/adhkar/*.json` وتحقّقها
│   └── presentation/           شاشة الأقسام وشاشة القسم نفسه
│
├── features/reminders/         سبع تذكيرات: خمسة بعد الصلوات، واثنان للأذكار
│   ├── domain/                 notification_settings، prayer_id، place، reminder_copy،
│   │                           الخطة (reminder_planner) والمنافذ: prayer_time_source،
│   │                           reminder_scheduler، device_location
│   ├── data/                   مواعيد الصلاة بـ adhan_dart (أم القرى)، التنفيذ بـ
│   │                           flutter_local_notifications، الموقع بـ geolocator
│   └── presentation/           شيت الإعدادات واختيار المدينة
│
└── features/sebha/
    ├── domain/                   القواعد فقط: لا Flutter ولا تخزين ولا شاشة
    │   ├── entities/             dhikr، dhikr_entry (ذكر + عدده)، sebha_library (القائمة
    │   │                         بترتيبها)، sebha_target، sebha_state
    │   ├── repositories/         dhikr_repository (الأذكار المشحونة)،
    │   │                         sebha_repository (الحفظ والقراءة)
    │   └── usecases/             tap_count، reset_count، change_target، select_dhikr،
    │                             set_muted، restore_state، load_sebha_state،
    │                             add_dhikr، update_dhikr، delete_dhikr،
    │                             reorder_dhikr، reset_library
    │
    ├── data/                     التنفيذ: من أين تأتي البيانات وكيف تُحفظ
    │   ├── datasources/          dhikr_local_datasource (السبعة المشحونة)،
    │   │                         sebha_local_datasource (مفاتيح التخزين)
    │   ├── models/               sebha_snapshot_model (القراءة والكتابة والتحقق)
    │   └── repositories/         التنفيذ الفعلي للواجهتين
    │
    └── presentation/             الشاشة والحالة والرسم
        ├── providers/            ربط Riverpod لكل شيء (الحقن هنا)
        ├── controller/           sebha_controller (Notifier) و sebha_ui_state
        ├── screens/              sebha_screen، adhkar_manager_screen
        ├── widgets/              الشريط العلوي، العداد، الأهداف، سطر التلميح،
        │                         قائمة الأذكار، كارت الإتمام، الخلفية، الأيقونات، الأزرار
        └── strand/               هندسة السبحة + رسم الخرز (CustomPainter)
```

### اتجاه البيانات

```
الشاشة → Controller (Riverpod) → UseCase → Repository (واجهة)
                                              ↑
                                    RepositoryImpl → DataSource → التخزين على الجهاز
```

- **domain** ما يعرفش Flutter خالص: ينفع يتنقل لأي مشروع Dart، واختباره سريع.
- **data** هو اللي يعرف إن التخزين `SharedPreferences` وإن الأصوات ملفات في `assets/`.
- **presentation** هو اللي يعرف الشكل: الرسم، الحركة، الصوت، الهزّ.
- **الحقن**: كل شيء `Provider` في `presentation/providers/sebha_providers.dart`، والربط النهائي في `main.dart`. الاختبارات تستبدل التخزين والصوت والهزّ ببدائل بدون أي تعديل في الشاشة.
- **إدارة الحالة**: Riverpod (`Notifier` + `NotifierProvider`).
- **العدد بيخص الذكر**: `DhikrEntry` = الذكر + عدده، و`SebhaLibrary` هي القائمة المرتّبة. عشان كده كل ذكر ليه عدده، والذكر اللي بتضيفه بياخد العدد اللي كتبته.

---

## تخصيص الأذكار

من زر القائمة (☰) في الشريط العلوي → «تخصيص الأذكار»:

- **إضافة**: اسم + نص الذكر + العدد. بيتضاف في آخر القائمة وبيبقى هو الذكر اللي على الشاشة.
- **تعديل**: الاسم والعدد لأي ذكر، ونص الذكر كمان لو هو من عندك.
- **حذف**: أي ذكر ما عدا آخر ذكر في القائمة (لازم يفضل حاجة تتعدّ).
- **ترتيب**: اسحب من المقبض (⋮⋮) على يمين كل سطر. السبع الأصلية بتتحرك زي المضافين.
- **«الأصل»**: يرجّع السبعة الأصلية بترتيبهم وأعدادهم. العدّادات الجارية ما بتتلمسش، والعدّاد اللي بيخص ذكر اتحذف بيروح معاه.

الذكر اللي بتضيفه من غير صوت: مفيش تسجيل ليه، ومفيش TTS في التطبيق. التسجيلات المشحونة زي ما هي.

---

## إضافة ذكر جديد للكتالوج (للذكر اللي معاه تسجيل)

لو عندك تسجيل جديد وعايزه يبقى من الأذكار المشحونة مع التطبيق:

1. حطّ المقطع الصوتي في `assets/audio/` (mp3 قصير، mono).
2. افتح `lib/features/sebha/data/datasources/dhikr_local_datasource.dart` وضيف عنصر واحد في آخر القائمة:

```dart
Dhikr(
  id: 'tahmid2',                       // معرّف ثابت، وهو مفتاح عدّاد الذكر
  name: 'تحميد',                        // الاسم اللي يظهر في الشريط العلوي
  text: 'الْحَمْدُ لِلَّهِ',              // النص الكامل على الشاشة
  audioAsset: 'assets/audio/tahmid2.mp3',
  unit: 'تحميدة',                       // الاسم في كارت الإتمام
  source: '«...» — رواه مسلم (223)',     // السطر الكامل تحت الاسم
  row: 'الحمد لله تملأ الميزان — مسلم 223', // نفس السطر مختصرًا في القائمة
  payoffMultiplier: 10,                 // اختياري: لو الحسنة بعشرة
),
```

3. خلاص. الذكر الجديد بيظهر آخر القائمة لكل مستخدم لسه ما خصّصش، واللي خصّص قائمته بيلاقيه في «الأصل».

> لو ضفت صوت جديد لازم يكون من تسجيله هو. ممنوع أي TTS.

---

## الأقسام وأذكار الصباح والمساء

النص مش مكتوب في Dart. كل قسم ملف JSON في `assets/adhkar/`:

```json
{
  "id": "morning", "name": "أذكار الصباح",
  "items": [
    { "id": "morning-01", "order": 1, "text": "…", "count": 1, "source": "حصن المسلم — ورد الصباح والمساء، البند 1" }
  ]
}
```

- الملف بيتقرأ مرة واحدة قبل أول فريم في `main.dart`، وبيتخزّن في `adhkarCategoriesProvider`.
- قسم ملفه مش موجود مش بيتعرض خالص، عشان ما يبقاش فيه قسم فاضي. النص الديني ما يتكتبش بالتخمين: بيتنقل آليًا من نسخة منشورة، والمرجع لكل بند في `source`.
- لو عايز تضيف قسم: حط الملف في `assets/adhkar/` وضيف مساره في `AdhkarAssetDataSource.paths`. الشكل واحد، والباقي بيتظبط لوحده.
- «إضافة ذكر» اللي من عند صاحبه لسه في العدّاد نفسه (`تخصيص الأذكار`)، ودي مش بتتلمس لما تعدّل ملفات الأقسام.

## التيجان السبعة

- **المصدر**: «التيجان السبعة» اسم متعارف عليه لمجموعة أذكار جمعها العلماء، مش حديث واحد. عشان كده كل تاج في `assets/adhkar/crowns.json` واخد دليله هو: تاج الذكر (البخاري ٦٤٠٣ ومسلم ٢٦٩١)، تاج التسبيح (مسلم ٢٧٢٦)، تاج الدعاء (البقرة ٢٠١)، تاج الاستغفار (البخاري ٦٣٠٦)، تاج التحصين (أبو داود ٥٠٨٨ والترمذي ٣٣٨٨)، تاج تفريج الكرب (الأنبياء ٨٧)، تاج راحة البال (البخاري ٦٣٨٤).
- **العدد**: من نص الدليل نفسه. اللي الدليل فيه عدد (١٠٠، ٣، ٣) واخد عدده، واللي مفيش فيه عدد بيتقال مرة واحدة، ومفيش رقم اتخترع.
- **الشكل**: كل تاج مرسوم بـ `CustomPainter` في `presentation/widgets/crown_art.dart`، بنفس ذهب الخرز، ولكل تاج حجره بلونه. فوق التاج صف السبعة: اللي اتلبس دهب، واللي بيتقال عليه النور، والباقي باهت.
- **الحركة**: التاج بيكبر لمسة مع كل ضغطة، والضوء اللي وراه بيكبر مع العد، وفي الآخر دايرة نور بتطلع منه وبيتقفل على «لبست التيجان السبعة». الحركة كلها على `TweenAnimationBuilder`، ما فيش `AnimationController` شغال على طول.
- **الويب**: نفس الملف ونفس الشكل (`adhkar/crowns.json` و`crownSvg` في `app.js`)، بس الرسم SVG بدل الـ painter.

## التذكيرات

- سبع تذكيرات: خمسة بعد الصلوات الخمس، وتذكير الصباح وتذكير المساء. كل واحد ليه مفتاح، وفوقهم مفتاح واحد بيقفلهم كلهم، ووقت التذكير بعد الصلاة قابل للتعديل (١٠ دقايق في الأصل).
- مواعيد الصلاة بتتحسب على الجهاز من غير نت: `adhan_dart` بطريقة أم القرى، والمدينة في الأصل جدة وفي قائمة مدن، و«استخدم موقعي» بـ `geolocator` وبيرجع للمدينة لو الإذن اترفض.
- المنطقة الزمنية بتتقرأ من الجهاز (`flutter_timezone`) ومش مفترضة UTC؛ دي كانت المشكلة اللي خلت التذكير القديم يضرب في ساعة غلط.
- الجدول نافذة سبعة أيام لكل تذكير، بتتبني من جديد كل مرة التطبيق يفتح أو يرجع للمقدمة أو بعد إعادة تشغيل الجهاز أو تغيير المنطقة الزمنية، والنسخة القديمة بتتشال كلها قبل ما الجديدة تتحط، فما فيش تكرار.
- النص بيتغيّر كل يوم: ست جمل لكل صلاة وتمانية للأذكار، والاختيار بيوم السنة، فاليومين الورا بعض مش بيتكرروا.
- `ReminderScheduler` منفذ في الـ domain؛ تنفيذه في `data/` بـ `flutter_local_notifications`. الاختبارات بتستخدم نسخة مزيفة بتسجّل اللي اتطلب منها.
- لما التذكير يتشغّل: التطبيق بيطلب الإذن، ولو اترفض بيقول كده صريح وما بيدّعيش إن التذكير اتظبط. الاختيار نفسه بيتحفظ.
- الضغط على الإشعار بيفتح القسم بتاعه، ولو التطبيق كان مقفول بيفتح عليه برضه.
- على Android: `POST_NOTIFICATIONS` و`RECEIVE_BOOT_COMPLETED` و`SCHEDULE_EXACT_ALARM` و`ACCESS_COARSE_LOCATION` في الـ manifest، والمنبه الدقيق بيرجع لمنبه غير دقيق لو النظام رفض الإذن، و`compileSdk = 37` مطلوب للإشعارات. ما فيش طلب استثناء من تحسين البطارية: المنبه الدقيق بـ `allowWhileIdle` هو اللي بيشتغل في الـ Doze، والاستثناء مقيد في Play.
- على iOS: `NSLocationWhenInUseUsageDescription` مطلوب للموقع، و`AppDelegate.swift` ما اتلمسش، فالتذكير بيوصل والتطبيق مقفول.
- **محتاج تجربة على جهاز حقيقي**: الاختبارات بتغطي القواعد والجدول وإعادة البناء بعد إعادة التشغيل وتغيير المنطقة الزمنية، لكن وصول الإشعار نفسه في ميعاده ما اتأكدش من هنا.

## الحفظ

المفاتيح هي نفس مفاتيح نسخة الويب، والقراءة بتتحمّل الشكل القديم برضه:

| المفتاح | القيمة |
| --- | --- |
| `sebha.v1` | `dhikr`، `target`، `counts`، `adhkar`، `sessions`، `reminders`، `notifications` |
| `sebha.muted` | `1` أو `0` |

`adhkar` هي القائمة بترتيبها، كل عنصر:

```json
{ "id": "tasbih", "text": "سُبْحَانَ اللَّهِ", "count": 33, "custom": false, "audio": "tasbih.mp3", "name": "تسبيح" }
```

- `count` رقم صحيح دايمًا: العدد اللي بيخص البند أو الذكر. العدّ المفتوح مش هنا، هو `target: "free"` في السجل نفسه.
- `audio` اسم ملف المقطع للأذكار المشحونة، و`null` للذكر المضاف.
- `name` **حقل زيادة على الشكل المشترك**: الشكل المشترك مفيهوش مكان لاسم بعد التعديل، والتطبيقين بيتجاهلوا أي حقل مش عارفينه، فالسجل بيتقرأ في الاتنين. لو الاسم مش موجود، الاسم بيتبني من أول كلمات النص.

`sessions` هي مكانك في كل قسم:

```json
{ "morning": { "index": 4, "count": 2 }, "evening": { "index": 0, "count": 0 } }
```

`reminders` هي التذكيرات:

```json
{ "morning": { "enabled": true, "time": "05:40", "category": "morning" }, "evening": { "enabled": false, "time": "18:00", "category": "evening" } }
```

الاتنين **حقلين زيادة على الشكل المشترك** زي `name`: نسخة الويب بتتجاهلهم، وسجل من غيرهم بيفتح بكل قسم من أوله وبالتذكيرات مقفولة. لو حصل إن السجل اتكتب من الويب، الحقول الزيادة بتضيع وترجع زي ما هي بعد أول تعديل من التطبيق.

`notifications` هي مفتاح التذكيرات ومفتاح الصلوات ومكان الحساب:

```json
{ "enabled": true, "offset": 10, "prayers": { "fajr": true, "dhuhr": false, "asr": false, "maghrib": false, "isha": false }, "place": { "id": "jeddah", "name": "جدة", "lat": 21.4858, "lon": 39.1925 } }
```

سجل من غير `notifications` بيفتح بمفتاح التذكيرات شغال والصلوات مقفولة وجدة مكانًا، يعني زي سجل قبل الميزة بالظبط.

وقواعد القراءة زي الويب بالظبط: ذكر غير معروف يرجع للأول، سجل من غير `adhkar` بيتحمّل كالسبعة الأصلية بترتيبهم، الترتيب اللي في السجل هو ترتيب صاحبه، العدادت لازم تكون أرقام موجبة لأذكار موجودة، وأي ملف تالف يرجع لحالة جديدة من غير ما التطبيق يقع.

---

## الخطوط والأصوات

- **الخطوط**: نفس خطوط الويب (Cairo للواجهة، Amiri لنص الذكر)، محوّلة إلى TTF لأن Flutter ما يقرأش woff2.
- **الأصوات**: `assets/audio/*.mp3` مقطوعة من تسجيل واحد، و`done.wav` جرس إتمام العدد.
- **الأيقونات**: مرسومة بـ `CustomPainter` بنفس مسارات الويب، عشان كده ما فيش خط أيقونات Material في الحزمة.
- **أيقونة التطبيق**: شعار سبحة نفسه اللي على الويب (`assets/icon-512.png`): علامة الخرز المتوهجة على أرضية التطبيق الغامقة. أندرويد بياخد أيقونة adaptive (خلفية + العلامة لوحدها في المنطقة الآمنة) لكل الكثافات، وiOS بياخد المربع الكامل بكل مقاساته. الملفات مولّدة من نفس الشعار، فمفيش نسخة تانية للعلامة.

---

## ملاحظات

- المشروع ما اترفعش على GitHub ولا اتنشر في أي متجر. النشر قرار صاحبه.
- نسخة الويب في `hapashy/sebha` ما اتغيّرتش من هنا.
- لو حبيت تغيّر الشكل: كل ألوان السبحة في `presentation/strand/stone_palette.dart`، وكل المقاسات في `presentation/widgets/stage_metrics.dart`، وهندسة الخيط والخرز في `presentation/strand/strand_geometry.dart`.


---

## English

A dhikr and tasbih counter for Android and iOS, in Flutter and Dart, written with Clean Architecture and Riverpod. Every recorded dhikr plays the owner's own voice; nothing in this project synthesises speech.

**What it does.** It opens on three sections: أذكار الصباح (24 items) and أذكار المساء (28 items) from حصن المسلم, each item counted to its own printed number and the section moving on by itself, with the place kept per section; and تسبيح, the counter. It also carries seven reminders: one after each of the five prayers, and one for the morning adhkar and one for the evening, each with its own switch, all of them behind one master switch, with prayer times calculated on the phone by Umm al-Qura for a city he picks or his own position. Count on a strand of 33, 99 or 100 stones, or count openly. Each tap adds a bead, buzzes, and plays that dhikr's recording. Progress, the selected dhikr, the mute switch and the whole list of adhkar survive a restart. The list is editable: add a dhikr with its own words and count, rename, delete, and drag the whole list into any order. A dhikr you add has no recording, so it counts silently.

**Architecture.** `lib/core` holds the cross-cutting pieces (theme, strings, storage and audio ports, haptics). Three features, each split into `domain`, `data` and `presentation`: `sebha` (the counter, its list and its strand), `sections` (the adhkar sections read from JSON, one item at a time on the same strand) and `reminders` (seven of them, the five prayers and the two adhkar slots). Domain layers import no Flutter at all; repositories are implemented over ports (`KeyValueStore`, `ReminderScheduler`, `PrayerTimeSource`, `DeviceLocation`), so the rules are tested without a device.

**Run it.**

```bash
flutter pub get
flutter run
```

`flutter analyze` and `flutter test` are expected to be clean. Golden renders of the screens are regenerated with `SEBHA_GOLDENS=1 flutter test --update-goldens test/golden`.

**Adding a dhikr with a recording** is one entry in `lib/features/sebha/data/datasources/dhikr_local_datasource.dart` plus the clip in `assets/audio/`. Adding one without a recording needs no code at all: it is done from the app's own list settings.

**Adhkar text** is data, in `assets/adhkar/`, so a web build can read the same files. It is copied from published copies by script, never typed, and sources and every open question are recorded in `assets/adhkar/README.md`.

**Reminders** use `flutter_local_notifications`, with the prayer times from `adhan_dart` and the device zone from `flutter_timezone`. They have not been tried on a real device yet: the plan, the rotation, the permission flow and the rebuild after a reboot or a timezone change are all tested, but delivery at the chosen minute is unproven.

**The APK** is built by `.github/workflows/android.yml` on a `v*` tag, because the machine this was written on cannot finish a release build. The workflow needs `permissions: contents: write` to attach the APK to the release.

**Screenshots** are in `docs/screenshots/`, rendered from the golden tests: `sections.png`, `morning.png`, `evening.png`, `reminders.png`, `counter-33.png`, `counter-99.png`, `dhikr-picker.png`, `adhkar-list.png`, `add-dhikr.png`, `completion.png`.
