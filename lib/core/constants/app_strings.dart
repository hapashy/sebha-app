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
