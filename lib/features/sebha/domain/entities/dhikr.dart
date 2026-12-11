/// One dhikr: the words, the recording of them when there is one, and the line
/// it comes from.
///
/// Pure data with no Flutter import, so the domain stays portable.
class Dhikr {
  const Dhikr({
    required this.id,
    required this.name,
    required this.text,
    required this.unit,
    this.audioAsset,
    this.source = '',
    this.row = '',
    this.payoffMultiplier,
    this.isCustom = false,
  });

  /// Stable id, also the key the counts are stored under.
  final String id;

  /// The short name in the top bar, such as «تسبيح».
  final String name;

  /// The full Arabic text shown on the stage.
  final String text;

  /// The noun used on the completion card, such as «تسبيحة».
  final String unit;

  /// The recording of exactly this dhikr, bundled in `assets/audio/`.
  ///
  /// Null for a dhikr the owner added: the app never synthesises speech, so a
  /// custom dhikr simply has no sound.
  final String? audioAsset;

  /// The hadith line shown under the name, in full.
  final String source;

  /// The same line, shortened for the picker row.
  final String row;

  /// How many rewards one count is worth, when the hadith says so
  /// (the salawat is worth ten). Null means one for one.
  final int? payoffMultiplier;

  /// Added by the owner rather than shipped with the app.
  final bool isCustom;

  bool get hasAudio => audioAsset != null;

  bool get hasPayoff => payoffMultiplier != null;

  bool get hasSource => source.isNotEmpty;

  int payoff(int count) => count * (payoffMultiplier ?? 1);

  /// The parts the owner may change: the name, and the words of a dhikr they
  /// added (a shipped dhikr's words come back from the catalog on every read).
  Dhikr copyWith({String? name, String? text}) => Dhikr(
        id: id,
        name: name ?? this.name,
        text: text ?? this.text,
        unit: isCustom ? (name ?? this.name) : unit,
        audioAsset: audioAsset,
        source: source,
        row: row,
        payoffMultiplier: payoffMultiplier,
        isCustom: isCustom,
      );

  @override
  bool operator ==(Object other) =>
      other is Dhikr &&
      other.id == id &&
      other.name == name &&
      other.text == text &&
      other.unit == unit &&
      other.audioAsset == audioAsset &&
      other.source == source &&
      other.row == row &&
      other.payoffMultiplier == payoffMultiplier &&
      other.isCustom == isCustom;

  @override
  int get hashCode => Object.hash(
        id,
        name,
        text,
        unit,
        audioAsset,
        source,
        row,
        payoffMultiplier,
        isCustom,
      );

  @override
  String toString() => 'Dhikr($id, $name${isCustom ? ', custom' : ''})';
}
