import '../entities/adhkar_category.dart';

/// Where the sections and their text come from.
///
/// The text is not written in Dart: it is copied from a published copy into
/// JSON under `assets/adhkar/`, so the app and the web app read the same file
/// and the words are never retyped.
abstract interface class AdhkarContentRepository {
  /// The sections the app ships, in the order they are offered.
  Future<List<AdhkarCategory>> categories();
}
