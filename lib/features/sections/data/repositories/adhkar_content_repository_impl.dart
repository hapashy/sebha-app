import '../../domain/entities/adhkar_category.dart';
import '../../domain/repositories/adhkar_content_repository.dart';
import '../datasources/adhkar_asset_datasource.dart';

/// The sections, read once from the bundle and kept in memory.
class AdhkarContentRepositoryImpl implements AdhkarContentRepository {
  AdhkarContentRepositoryImpl([this._source = const AdhkarAssetDataSource()]);

  final AdhkarAssetDataSource _source;
  List<AdhkarCategory>? _cache;

  @override
  Future<List<AdhkarCategory>> categories() async =>
      _cache ??= await _source.readAll();
}
