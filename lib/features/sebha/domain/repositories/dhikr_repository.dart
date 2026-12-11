import '../entities/dhikr.dart';

/// The list of adhkar the app ships with.
abstract interface class DhikrRepository {
  List<Dhikr> get all;

  Dhikr get first;

  Dhikr? byId(String id);

  bool contains(String id);
}
