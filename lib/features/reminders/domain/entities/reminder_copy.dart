import 'prayer_id.dart';

/// One notification's words: a short title and a line of body.
class ReminderLine {
  const ReminderLine(this.title, this.body);

  final String title;
  final String body;

  @override
  String toString() => '$title — $body';
}

/// Every word the notifications say, and how they take turns.
///
/// Seven reminders, each with its own small pool. The line for a day is picked
/// by the day's number in the calendar, so consecutive days are always
/// different lines and a pool comes round again only after it is exhausted.
/// Nothing here is generated: the owner approved these lines.
abstract final class ReminderCopy {
  static const List<ReminderLine> morning = <ReminderLine>[
    ReminderLine('صباحك على خير', 'خد دقيقتين هدوء قبل ما يومك يبدأ.'),
    ReminderLine('الصبح لسه بيبدأ', 'شوية ذكر على مهل، والقلب يبقى أخف.'),
    ReminderLine('صباح الطمأنينة', 'أذكار الصباح مستنياك، وقت ما تحب.'),
    ReminderLine('قبل أول فنجان', 'ابدأ يومك بسكينة صغيرة.'),
    ReminderLine('يومك على راحتك', 'حبة ذكر الأول، وبعدها كمّل عادي.'),
    ReminderLine('لحظة لنفسك', 'الصبح أحسن وقت تهدّي فيه بالك.'),
    ReminderLine('صباح هادي', 'فيه كلام حلو تقوله الصبح، موجود هنا.'),
    ReminderLine('ابدأ من هنا', 'أذكار الصباح جاهزة، من غير استعجال.'),
  ];

  static const List<ReminderLine> evening = <ReminderLine>[
    ReminderLine('مساء الخير', 'قبل ما اليوم يقفل، خد دقيقتين لنفسك.'),
    ReminderLine('مساء هادي', 'شوية ذكر يهدّي اللي فات من اليوم.'),
    ReminderLine('اليوم خلص تقريبًا', 'أذكار المساء مستنياك على مهلك.'),
    ReminderLine('وقت السكون', 'دقيقتين هدوء، وتسيب يومك وراك.'),
    ReminderLine('مساء الطمأنينة', 'لسه فيه وقت يهدّي بالك قبل النوم.'),
    ReminderLine('قبل ما تنام', 'حبة ذكر وانت مرتاح، وبعدها ارتاح أكتر.'),
    ReminderLine('آخر اليوم', 'أذكار المساء جاهزة، وقت ما تحب.'),
    ReminderLine('خفّف يومك', 'شوية ذكر بتخلي الليلة أخف.'),
  ];

  static const List<ReminderLine> fajr = <ReminderLine>[
    ReminderLine('خلصت الفجر', 'ختمها بسبحان الله وبحمده، وابدأ يومك على خير.'),
    ReminderLine('صباحك بدأ', 'تسبيح صغير بعد الفجر، وقلبك مطمّن.'),
    ReminderLine('بعد الفجر', 'لسه فيه وقت تسبّح وتكبّر قبل ما يومك يزحمك.'),
    ReminderLine('ختم الصلاة', 'التسبيح بعد الفجر أحلى بداية ليومك.'),
    ReminderLine('نور الصبح', 'دقيقة تسبيح وانت لسه صاحي، وبعدها كمّل.'),
    ReminderLine('أول اليوم', 'سبّح وكبّر، وخلي أول حاجة في يومك ذكر.'),
  ];

  static const List<ReminderLine> dhuhr = <ReminderLine>[
    ReminderLine('خلصت الظهر', 'ختمها بتسبيح وتكبير، وارجع ليومك أخف.'),
    ReminderLine('وقفة صغيرة', 'دقيقة تسبيح بعد الظهر تكفي.'),
    ReminderLine('بعد الظهر', 'قبل ما ترجع لشغلك، سبّح شوية.'),
    ReminderLine('ختم الصلاة', 'تسبيح وتكبير بعد الظهر، وبعدها كمّل عادي.'),
    ReminderLine('نص اليوم', 'وقفة ذكر صغيرة في وسط اليوم بتفرق.'),
    ReminderLine('رجعت من الصلاة', 'خد دقيقة تسبيح قبل ما الدنيا تشدك تاني.'),
  ];

  static const List<ReminderLine> asr = <ReminderLine>[
    ReminderLine('خلصت العصر', 'ختمها بذكر، ويومك يبقى أخف.'),
    ReminderLine('العصر خلص', 'دقيقة تسبيح، وبعدها كمّل على مهلك.'),
    ReminderLine('وقفة بعد العصر', 'سبّح وكبّر، وده يومك لسه في نصه.'),
    ReminderLine('ختم الصلاة', 'حبة ذكر بعد العصر، والقلب يهدى.'),
    ReminderLine('بعد الضهرية', 'شوية تسبيح وانت راجع، وبعدها كمّل.'),
    ReminderLine('وقت العصر', 'دقيقة ذكر بتخلي باقي اليوم أهدى.'),
  ];

  static const List<ReminderLine> maghrib = <ReminderLine>[
    ReminderLine('خلصت المغرب', 'ختمها بتسبيح، والليل يبدأ على خير.'),
    ReminderLine('وقت المساء', 'بعد المغرب، دقيقة ذكر وانت مرتاح.'),
    ReminderLine('ختم الصلاة', 'سبّح وكبّر بعد المغرب، وبعدها ارتاح.'),
    ReminderLine('مساء هادي', 'تسبيح بعد المغرب يخلي الليلة أخف.'),
    ReminderLine('المغرب خلص', 'وقفة ذكر صغيرة قبل ما الليل يبدأ.'),
    ReminderLine('بداية الليل', 'ختم صلاتك بذكر، وارتاح براحتك.'),
  ];

  static const List<ReminderLine> isha = <ReminderLine>[
    ReminderLine('خلصت العشاء', 'ختم صلاتك بذكر، وقبل ما تنام اطمن.'),
    ReminderLine('آخر الصلوات', 'تسبيح صغير بعد العشاء، وتنام على خير.'),
    ReminderLine('قبل النوم', 'سبّح وكبّر، وبعدها ارتاح براحتك.'),
    ReminderLine('ختم اليوم', 'حبة ذكر بعد العشاء تقفل يومك على خير.'),
    ReminderLine('العشاء خلص', 'دقيقة تسبيح، وبعدها نوم هادي.'),
    ReminderLine('آخر اليوم', 'سبّح شوية وانت مرتاح، وده يومك خلص على خير.'),
  ];

  /// The pool a prayer draws from.
  static List<ReminderLine> poolForPrayer(PrayerId prayer) => switch (prayer) {
        PrayerId.fajr => fajr,
        PrayerId.dhuhr => dhuhr,
        PrayerId.asr => asr,
        PrayerId.maghrib => maghrib,
        PrayerId.isha => isha,
      };

  static ReminderLine forPrayer(PrayerId prayer, DateTime day) {
    final List<ReminderLine> pool = poolForPrayer(prayer);
    return pool[indexForDay(day, pool.length)];
  }

  static ReminderLine forMorning(DateTime day) =>
      morning[indexForDay(day, morning.length)];

  static ReminderLine forEvening(DateTime day) =>
      evening[indexForDay(day, evening.length)];

  /// Which line a calendar day takes from a pool of [length].
  ///
  /// The day's number since the epoch, so the turn is stable for a date and
  /// different from the day before it.
  static int indexForDay(DateTime day, int length) {
    final int days = DateTime.utc(day.year, day.month, day.day)
        .difference(DateTime.utc(1970))
        .inDays;
    final int index = days % length;
    return index < 0 ? index + length : index;
  }
}
