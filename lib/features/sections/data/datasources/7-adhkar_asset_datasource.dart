import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../../domain/entities/adhkar_category.dart';
import '../models/adhkar_category_model.dart';

/// Reads the section files out of the bundle.
///
/// A section whose file is not bundled is simply not offered: a section is only
/// listed once its text is copied from a published copy and checked, so a
/// missing file is a section that is not ready, never a section that is empty.
class AdhkarAssetDataSource {
  const AdhkarAssetDataSource();

  /// The files, in the order the sections are offered.
  static const List<String> paths = <String>[
    'assets/adhkar/morning.json',
    'assets/adhkar/evening.json',
    'assets/adhkar/crowns.json',
    'assets/adhkar/tasbih.json',
  ];

  Future<List<AdhkarCategory>> readAll() async {
    final List<AdhkarCategory> categories = <AdhkarCategory>[];
    for (final String path in paths) {
      final AdhkarCategory? category = await _read(path);
      if (category != null) categories.add(category);
    }
    return categories;
  }

  Future<AdhkarCategory?> _read(String path) async {
    final String raw;
    try {
      raw = await rootBundle.loadString(path);
    } on Object {
      // Not bundled: the section is not ready.
      return null;
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException {
      return null;
    }

    return AdhkarCategoryModel.tryParse(decoded, fallbackId: _idFrom(path));
  }

  /// `assets/adhkar/morning.json` reads as `morning`.
  static String _idFrom(String path) {
    final int slash = path.lastIndexOf('/');
    final String name = slash < 0 ? path : path.substring(slash + 1);
    final int dot = name.lastIndexOf('.');
    return dot < 0 ? name : name.substring(0, dot);
  }
}
