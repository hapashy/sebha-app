/// Every word the user reads, in one place, in the same Arabic the web app uses.
abstract final class AppStrings {
  static const String appName = 'سبحة';
  static const String appTitle = 'سبحة — عدّاد الذكر';

  // Top bar.
  static const String resetCounter = 'تصفير العداد';
  static const String mute = 'كتم الصوت';
  static const String unmute = 'تشغيل الصوت';
  static const String changeDhikr = 'تغيير الذكر';

  // Stage.
  static const String tapToCount = 'اضغط للتسبيح';
  static const String infiniteTarget = '∞';

  // Controls.
  static const String tapHint = 'اضغط في أي مكان للتسبيح';
  static const String undo = 'تراجع';

  // Picker.
  static const String dhikrSheetTitle = 'الذكر';
  static const String chooseDhikr = 'اختر الذكر';

  // Completion card.
  static const String completed = 'تمّت';
  static const String completedAria = 'تمّ العدد';
  static const String newRound = 'دورة جديدة';
  static const String keepGoing = 'استمر';

  // Managing the list.
  static const String manageDhikr = 'تخصيص الأذكار';
  static const String manageHint = 'اسحب من المقبض لتغيير الترتيب';
  static const String addDhikr = 'إضافة ذكر';
  static const String edit = 'تعديل';
  static const String delete = 'حذف';
  static const String restoreOriginal = 'الأصل';
  static const String newDhikrTitle = 'ذكر جديد';
  static const String editDhikrTitle = 'تعديل الذكر';
  static const String nameLabel = 'الاسم';
  static const String textLabel = 'نص الذكر';
  static const String countLabel = 'العدد';
  static const String save = 'حفظ';
  static const String cancel = 'إلغاء';
  static const String customBadge = 'مخصّص';
  static const String nameRequired = 'اكتب اسم الذكر';
  static const String textRequired = 'اكتب نص الذكر';
  static const String countInvalid = 'العدد لازم يكون رقم أكبر من صفر';
  static const String cannotDeleteLast = 'لازم يفضل ذكر واحد على الأقل';
  static const String shippedNotDeletable = 'الذكر الأصلي ما بينحذفش';
  static const String noAudioForCustom = 'بدون تسجيل صوتي';
  static const String back = 'رجوع';

  static String countOf(String label) => 'العدد $label';

  // Sections.
  static const String sectionsTitle = 'الأذكار';
  static const String sectionsTagline = 'صباحك ومساؤك وسبحتك';
  static const String sectionsFooter =
      'النصوص من «حصن المسلم» — د. سعيد بن علي بن وهف القحطاني';
  static const String openSection = 'افتح';
  static const String sectionTasbih = 'تسبيح';
  static const String sectionTasbihNote = 'العدّاد المفتوح';
  static const String sectionUnavailable = 'النص لسه بيتأكد';
  static const String sectionUnavailableNote =
      'ما ينفعش نعرض نص ديني قبل ما نتأكد منه من نسخة منشورة';
  static const String sessionTapHint = 'اضغط في أي مكان';
  static const String itemDoneNext = 'تمّت · اللي بعده';
  static const String sessionDone = 'خلصت الأذكار';
  static const String startOver = 'ابدأ من جديد';
  static const String previousItem = 'السابق';
  static const String nextItem = 'التالي';
  static const String resetSession = 'ابدأ القسم من الأول';
  static const String sessionFinished = 'تمّ القسم';
  static const String openCounter = 'افتح العدّاد';
  static const String loading = 'لحظة…';
  static const String sectionCrowns = 'التيجان السبعة';
  static const String sectionCrownsNote = 'سبعة تيجان';
  static const String crownsId = 'crowns';
  static const String crownWorn = 'لبست التاج';
  static const String crownWornNext = 'لبست التاج · اللي بعده';
  static const String crownsDoneTitle = 'لبست التيجان السبعة';
  static const String crownsDoneBody =
      'سبعة تيجان كاملة، من الذكر والتسبيح والدعاء والاستغفار والتحصين وتفريج الكرب وراحة البال.';
  static const String crownNote = 'كل تاج بنصه ومرجعه، والعدد من نص الدليل.';
  static const String sectionMorning = 'أذكار الصباح';
  static const String sectionEvening = 'أذكار المساء';

  static String adhkarCount(int count) => '$count أذكار';

  // Reminders.
  static const String reminders = 'التذكير';
  static const String morningReminder = 'تذكير الصباح';
  static const String eveningReminder = 'تذكير المساء';
  static const String reminderBody = 'وقت أذكارك';
  static const String reminderOn = 'مفعّل';
  static const String reminderOff = 'معطّل';
  static const String reminderHint =
      'التذكير بيوصلك في الوقت اللي تختاره، ويفتح القسم على طول.';
  static const String reminderPermissionDenied =
      'الصلاحية مرفوضة: اسمح بالإشعارات من إعدادات الجهاز عشان التذكير يوصلك.';
  static const String reminderSaved = 'اتحفظ التذكير';
  static const String done = 'تم';
  static String reminderAt(String time) => 'الساعة $time';

  // The seven reminders.
  static const String notifications = 'الإشعارات';
  static const String notificationsMaster = 'كل التذكيرات';
  static const String notificationsMasterSummary =
      'خمسة بعد الصلوات، واثنان للأذكار.';
  static const String notificationsMasterHint =
      'لمّا تقفلها كلها، مفيش أي إشعار هيوصلك.';
  static const String notificationsOffHint =
      'التذكيرات متوقفة. شغّلها عشان توصلك في وقتها.';
  static const String prayersGroup = 'بعد الصلوات';
  static const String adhkarGroup = 'أذكار الصباح والمساء';
  static const String offsetTitle = 'وقت التذكير بعد الصلاة';
  static const String placeTitle = 'المكان';
  static const String chooseCity = 'اختر المدينة';
  static const String useMyLocation = 'استخدم موقعي';
  static const String myLocation = 'موقعي الحالي';
  static const String locationUnavailable =
      'مقدرناش ناخد موقعك، وهنحسب على المدينة اللي اخترتها.';
  static const String locationReading = 'بندور على موقعك…';
  static const String prayersNotReady = 'بنحسب المواعيد…';

  static String offsetMinutes(int minutes) => minutes == 0
      ? 'مع الصلاة'
      : 'بعد الصلاة بـ $minutes دقيقة';

  /// `الفجر 05:12` — the prayer and the clock time it is at today.
  static String prayerAt(String prayer, String time) => '$prayer $time';

  static String sectionProgress(int done, int total) => '$done من $total';
  static String itemPosition(int position, int total) => '$position / $total';
  static String sessionDoneBody(String name) => 'خلّصت $name كلها.';

  // Toast lines.
  static const String alreadyZero = 'العداد صفر بالفعل';
  static const String cleared = 'تم التصفير';
  static const String soundMuted = 'الصوت مكتوم';
  static const String soundOn = 'الصوت مفعّل';
  static const String dhikrAdded = 'أضفنا الذكر';
  static const String dhikrUpdated = 'تم التعديل';
  static const String dhikrDeleted = 'تم الحذف';
  static const String libraryRestored = 'رجعت الأذكار الأصلية';

  static String targetLabel(int? count) => count == null ? 'مفتوح' : '$count';
  static String targetChanged(int? count) => 'الهدف ${targetLabel(count)}';
  static String targetChangedRestarted(int? count) =>
      'الهدف ${targetLabel(count)} — بدأنا من جديد';
  static String targetChipAria(int? count) =>
      count == null ? 'هدف مفتوح' : 'هدف $count';
  static String payoff(int prayers) =>
      'أي ${_thousands(prayers)} صلاة من الله عليك';

  /// `toLocaleString('en-US')`: 3,300 rather than 3300.
  static String _thousands(int value) {
    final String digits = value.abs().toString();
    final StringBuffer buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
      buffer.write(digits[i]);
    }
    return '${value < 0 ? '-' : ''}$buffer';
  }

  /// The same grouping for the counter itself.
  static String grouped(int value) => _thousands(value);
}
