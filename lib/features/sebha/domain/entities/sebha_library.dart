import 'dhikr.dart';
import 'dhikr_entry.dart';

/// The owner's list of adhkar, in the order they put it in.
///
/// It starts as the seven the app ships with. The owner can add to it, rename
/// what is in it, give any dhikr its own count, delete the ones they added, and
/// drag the whole list into any order.
class SebhaLibrary {
  const SebhaLibrary(this.entries);

  /// The shipped seven, in the shipped order, each counted to [count].
  factory SebhaLibrary.fromCatalog(
    List<Dhikr> catalog, {
    int count = 33,
  }) =>
      SebhaLibrary(<DhikrEntry>[
        for (final Dhikr dhikr in catalog) DhikrEntry(dhikr: dhikr, count: count),
      ]);

  final List<DhikrEntry> entries;

  bool get isEmpty => entries.isEmpty;

  DhikrEntry get first => entries.first;

  DhikrEntry? entryFor(String id) {
    for (final DhikrEntry entry in entries) {
      if (entry.id == id) return entry;
    }
    return null;
  }

  Dhikr? dhikrFor(String id) => entryFor(id)?.dhikr;

  bool contains(String id) => entryFor(id) != null;

  int indexOf(String id) {
    for (int i = 0; i < entries.length; i++) {
      if (entries[i].id == id) return i;
    }
    return -1;
  }

  /// The ids in order, which is all the storage needs to keep the order.
  List<String> get ids =>
      <String>[for (final DhikrEntry entry in entries) entry.id];

  SebhaLibrary add(DhikrEntry entry) =>
      SebhaLibrary(<DhikrEntry>[...entries, entry]);

  /// Replaces one entry, keeping its place.
  SebhaLibrary replace(DhikrEntry entry) => SebhaLibrary(<DhikrEntry>[
        for (final DhikrEntry existing in entries)
          if (existing.id == entry.id) entry else existing,
      ]);

  SebhaLibrary remove(String id) => SebhaLibrary(<DhikrEntry>[
        for (final DhikrEntry entry in entries)
          if (entry.id != id) entry,
      ]);

  /// Puts the entries in the order of [ids], dropping anything not listed and
  /// keeping the entries the list does not mention at the end.
  SebhaLibrary orderedBy(List<String> ids) {
    final List<DhikrEntry> ordered = <DhikrEntry>[];
    for (final String id in ids) {
      final DhikrEntry? entry = entryFor(id);
      if (entry != null) ordered.add(entry);
    }
    for (final DhikrEntry entry in entries) {
      if (!ordered.any((DhikrEntry e) => e.id == entry.id)) ordered.add(entry);
    }
    return SebhaLibrary(ordered);
  }

  /// Moves the entry at [oldIndex] to [newIndex], where [newIndex] is the place
  /// it ends up in the list once it has been lifted out.
  SebhaLibrary move(int oldIndex, int newIndex) {
    if (oldIndex < 0 || oldIndex >= entries.length) return this;
    int target = newIndex;
    if (target < 0) target = 0;
    if (target >= entries.length) target = entries.length - 1;
    if (target == oldIndex) return this;

    final List<DhikrEntry> next = <DhikrEntry>[...entries];
    final DhikrEntry moved = next.removeAt(oldIndex);
    next.insert(target, moved);
    return SebhaLibrary(next);
  }

  @override
  bool operator ==(Object other) {
    if (other is! SebhaLibrary || other.entries.length != entries.length) {
      return false;
    }
    for (int i = 0; i < entries.length; i++) {
      if (other.entries[i] != entries[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hashAll(entries);

  @override
  String toString() => 'SebhaLibrary($ids)';
}
