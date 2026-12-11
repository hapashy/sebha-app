import '../../domain/entities/dhikr.dart';

/// The shipped list of adhkar, one entry per dhikr, copied from the web app's
/// `DHIKR` array. Adding a dhikr is one entry here plus its clip in
/// `assets/audio/`: nothing else in the app needs to change.
class DhikrLocalDataSource {
  const DhikrLocalDataSource();

  List<Dhikr> get dhikrList => _dhikrList;

  static const List<Dhikr> _dhikrList = <Dhikr>[
    Dhikr(
      id: 'tasbih',
      name: 'تسبيح',
      text: 'سُبْحَانَ اللَّهِ',
      audioAsset: 'assets/audio/tasbih.mp3',
      unit: 'تسبيحة',
      source:
          '«أحبُّ الكلامِ إلى الله أربعٌ: سبحان الله، والحمد لله، ولا إله إلا الله، والله أكبر» — رواه مسلم (2137)',
      row: 'أحب الكلام إلى الله أربع — مسلم 2137',
    ),
    Dhikr(
      id: 'tahmid',
      name: 'تحميد',
      text: 'الْحَمْدُ لِلَّهِ',
      audioAsset: 'assets/audio/tahmid.mp3',
      unit: 'تحميدة',
      source: '«الحمدُ للهِ تملأُ الميزانَ» — رواه مسلم (223)',
      row: 'الحمد لله تملأ الميزان — مسلم 223',
    ),
    Dhikr(
      id: 'takbir',
      name: 'تكبير',
      text: 'اللَّهُ أَكْبَرُ',
      audioAsset: 'assets/audio/takbir.mp3',
      unit: 'تكبيرة',
      source:
          '«أحبُّ الكلامِ إلى الله أربعٌ: سبحان الله، والحمد لله، ولا إله إلا الله، والله أكبر» — رواه مسلم (2137)',
      row: 'أحب الكلام إلى الله أربع — مسلم 2137',
    ),
    Dhikr(
      id: 'tahlil',
      name: 'تهليل',
      text: 'لَا إِلَهَ إِلَّا اللَّهُ',
      audioAsset: 'assets/audio/tahlil.mp3',
      unit: 'تهليلة',
      source:
          '«أحبُّ الكلامِ إلى الله أربعٌ: سبحان الله، والحمد لله، ولا إله إلا الله، والله أكبر» — رواه مسلم (2137)',
      row: 'أحب الكلام إلى الله أربع — مسلم 2137',
    ),
    Dhikr(
      id: 'salawat',
      name: 'صلاة على النبي',
      text: 'اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ وَعَلَى آلِ مُحَمَّدٍ',
      audioAsset: 'assets/audio/salawat.mp3',
      unit: 'صلاة على النبي',
      source: '«من صلّى عليّ واحدةً صلّى الله عليه عشرًا» — صحيح مسلم (408)',
      row: 'من صلّى عليّ واحدةً صلّى الله عليه عشرًا — مسلم 408',
      payoffMultiplier: 10,
    ),
    Dhikr(
      id: 'istighfar',
      name: 'استغفار',
      text: 'أَسْتَغْفِرُ اللَّهَ',
      audioAsset: 'assets/audio/istighfar.mp3',
      unit: 'استغفارة',
      source: '«إني لأستغفر الله في اليوم مائة مرة» — صحيح مسلم (2702)',
      row: 'يستغفر في اليوم مائة مرة — مسلم 2702',
    ),
    Dhikr(
      id: 'subhan',
      name: 'سبحان الله وبحمده',
      text: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ، سُبْحَانَ اللَّهِ الْعَظِيمِ',
      audioAsset: 'assets/audio/subhan.mp3',
      unit: 'تسبيحة',
      source:
          '«كلمتان خفيفتان على اللسان، ثقيلتان في الميزان، حبيبتان إلى الرحمن: سبحان الله وبحمده، سبحان الله العظيم» — رواه البخاري (6406) ومسلم (2694)',
      row: 'كلمتان حبيبتان إلى الرحمن — البخاري 6406',
    ),
  ];
}
