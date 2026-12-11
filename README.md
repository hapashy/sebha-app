# سبحة — تطبيق Flutter

عدّاد الذكر بصوت صاحبه، مكتوب بـ Flutter و Dart على **Clean Architecture**، ونفس شكل السبحة والصوت اللي في نسخة الويب (`hapashy/sebha`).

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

### الفحص والاختبارات

```bash
flutter analyze   # لازم يطلع No issues found!
flutter test      # اختبارات الـ domain والـ data والواجهة
```

في اختبارات صور (goldens) للسبحة وللقائمة وللكارت ولشاشة التخصيص، متخطّاة في التشغيل العادي لأن الصورة تختلف من جهاز لجهاز:

```bash
SEBHA_GOLDENS=1 flutter test --update-goldens test/golden
```

الصور بتتكتب في `test/golden/goldens/`.

---

## ما يفعله التطبيق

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

## الحفظ

المفاتيح هي نفس مفاتيح نسخة الويب، والقراءة بتتحمّل الشكل القديم برضه:

| المفتاح | القيمة |
| --- | --- |
| `sebha.v1` | `dhikr`، `target`، `counts`، و`adhkar` |
| `sebha.muted` | `1` أو `0` |

`adhkar` هي القائمة بترتيبها، كل عنصر:

```json
{ "id": "tasbih", "text": "سُبْحَانَ اللَّهِ", "count": 33, "custom": false, "audio": "tasbih.mp3", "name": "تسبيح" }
```

- `count` رقم، أو النص `"free"` للعدّ المفتوح.
- `audio` اسم ملف المقطع للأذكار المشحونة، و`null` للذكر المضاف.
- `name` **حقل زيادة على الشكل المشترك**: الشكل المشترك مفيهوش مكان لاسم بعد التعديل، والتطبيقين بيتجاهلوا أي حقل مش عارفينه، فالسجل بيتقرأ في الاتنين. لو الاسم مش موجود، الاسم بيتبني من أول كلمات النص.

وقواعد القراءة زي الويب بالظبط: ذكر غير معروف يرجع للأول، سجل من غير `adhkar` بيتحمّل كالسبعة الأصلية بترتيبهم، الترتيب اللي في السجل هو ترتيب صاحبه، العدادت لازم تكون أرقام موجبة لأذكار موجودة، وأي ملف تالف يرجع لحالة جديدة من غير ما التطبيق يقع.

---

## الخطوط والأصوات

- **الخطوط**: نفس خطوط الويب (Cairo للواجهة، Amiri لنص الذكر)، محوّلة إلى TTF لأن Flutter ما يقرأش woff2.
- **الأصوات**: `assets/audio/*.mp3` مقطوعة من تسجيل واحد، و`done.wav` جرس إتمام العدد.
- **الأيقونات**: مرسومة بـ `CustomPainter` بنفس مسارات الويب، عشان كده ما فيش خط أيقونات Material في الحزمة.

---

## ملاحظات

- المشروع ما اترفعش على GitHub ولا اتنشر في أي متجر. النشر قرار صاحبه.
- نسخة الويب في `hapashy/sebha` ما اتغيّرتش من هنا.
- لو حبيت تغيّر الشكل: كل ألوان السبحة في `presentation/strand/stone_palette.dart`، وكل المقاسات في `presentation/widgets/stage_metrics.dart`، وهندسة الخيط والخرز في `presentation/strand/strand_geometry.dart`.


---

## English

A dhikr and tasbih counter for Android and iOS, in Flutter and Dart, written with Clean Architecture and Riverpod. Every recorded dhikr plays the owner's own voice; nothing in this project synthesises speech.

**What it does.** Count on a strand of 33, 99 or 100 stones, or count openly. Each tap adds a bead, buzzes, and plays that dhikr's recording. Progress, the selected dhikr, the mute switch and the whole list of adhkar survive a restart. The list is editable: add a dhikr with its own words and count, rename, delete, and drag the whole list into any order. A dhikr you add has no recording, so it counts silently.

**Architecture.** `lib/core` holds the cross-cutting pieces (theme, strings, storage and audio ports, haptics). `lib/features/sebha/domain` holds entities, repository interfaces and use cases and imports no Flutter at all. `lib/features/sebha/data` implements the repositories over a `KeyValueStore` port. `lib/features/sebha/presentation` holds the Riverpod wiring, the controller, the screens, and the strand drawn with `CustomPainter`.

**Run it.**

```bash
flutter pub get
flutter run
```

`flutter analyze` and `flutter test` are expected to be clean. Golden renders of the screens are regenerated with `SEBHA_GOLDENS=1 flutter test --update-goldens test/golden`.

**Adding a dhikr with a recording** is one entry in `lib/features/sebha/data/datasources/dhikr_local_datasource.dart` plus the clip in `assets/audio/`. Adding one without a recording needs no code at all: it is done from the app's own list settings.

**Adhkar text** is data, in `assets/adhkar/`, so a web build can read the same files. Sources and every open question are recorded in `assets/adhkar/README.md`.

**Screenshots** are in `docs/screenshots/`.
