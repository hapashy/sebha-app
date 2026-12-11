import 'dhikr.dart';

/// A dhikr as it sits in the owner's list: the dhikr itself and the count it is
/// counted to.
///
/// The count is a plain positive integer and it belongs to the dhikr, not to the
/// app: every dhikr carries its own target, and counting openly is a choice made
/// for the session rather than a value stored here.
class DhikrEntry {
  const DhikrEntry({required this.dhikr, required this.count})
      : assert(count > 0, 'a dhikr is counted to a positive number');

  final Dhikr dhikr;
  final int count;

  String get id => dhikr.id;

  bool get isCustom => dhikr.isCustom;

  DhikrEntry withCount(int count) => DhikrEntry(dhikr: dhikr, count: count);

  DhikrEntry withDhikr(Dhikr dhikr) => DhikrEntry(dhikr: dhikr, count: count);

  @override
  bool operator ==(Object other) =>
      other is DhikrEntry && other.dhikr == dhikr && other.count == count;

  @override
  int get hashCode => Object.hash(dhikr, count);

  @override
  String toString() => 'DhikrEntry(${dhikr.id}, $count)';
}
