import '../../domain/entities/dhikr.dart';
import '../../domain/repositories/dhikr_repository.dart';
import '../datasources/dhikr_local_datasource.dart';

/// The catalog, read from the shipped data source.
class DhikrRepositoryImpl implements DhikrRepository {
  DhikrRepositoryImpl([this._local = const DhikrLocalDataSource()]) {
    _byId = <String, Dhikr>{
      for (final Dhikr dhikr in _local.dhikrList) dhikr.id: dhikr,
    };
  }

  final DhikrLocalDataSource _local;
  late final Map<String, Dhikr> _byId;

  @override
  List<Dhikr> get all => _local.dhikrList;

  @override
  Dhikr get first => _local.dhikrList.first;

  @override
  Dhikr? byId(String id) => _byId[id];

  @override
  bool contains(String id) => _byId.containsKey(id);
}
