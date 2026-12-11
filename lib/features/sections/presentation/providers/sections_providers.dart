import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../sebha/presentation/providers/sebha_providers.dart';
import '../../data/repositories/adhkar_content_repository_impl.dart';
import '../../domain/entities/adhkar_category.dart';
import '../../domain/repositories/adhkar_content_repository.dart';
import '../../domain/usecases/move_session.dart';
import '../../domain/usecases/reset_session.dart';
import '../../domain/usecases/tap_session.dart';

/// Where the sections come from.
final Provider<AdhkarContentRepository> adhkarContentRepositoryProvider =
    Provider<AdhkarContentRepository>(
  (Ref ref) => AdhkarContentRepositoryImpl(),
);

/// The sections the app offers, read from the bundled files.
final FutureProvider<List<AdhkarCategory>> adhkarCategoriesProvider =
    FutureProvider<List<AdhkarCategory>>(
  (Ref ref) => ref.watch(adhkarContentRepositoryProvider).categories(),
);

// Use cases. The section progress lives in the same record as the counter, so
// these write through the same repository.

final Provider<TapSession> tapSessionProvider = Provider<TapSession>(
  (Ref ref) => TapSession(ref.watch(sebhaRepositoryProvider)),
);

final Provider<MoveSession> moveSessionProvider = Provider<MoveSession>(
  (Ref ref) => MoveSession(ref.watch(sebhaRepositoryProvider)),
);

final Provider<ResetSession> resetSessionProvider = Provider<ResetSession>(
  (Ref ref) => ResetSession(ref.watch(sebhaRepositoryProvider)),
);
