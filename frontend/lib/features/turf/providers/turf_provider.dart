import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/turf_repository.dart';
import '../../../shared/models/turf_model.dart';

final turfRepositoryProvider = Provider<TurfRepository>((ref) => TurfRepository());

final turfsProvider = FutureProvider<List<TurfModel>>((ref) async {
  final repository = ref.watch(turfRepositoryProvider);
  return repository.getArenas();
});

final turfProvider = FutureProvider.family<TurfModel?, String>((ref, id) async {
  final repository = ref.watch(turfRepositoryProvider);
  return repository.getArenaById(id);
});
