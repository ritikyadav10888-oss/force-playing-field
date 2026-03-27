import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/providers/auth_provider.dart';
import '../repositories/booking_repository.dart';
import '../../../shared/models/booking_model.dart';

final bookingRepositoryProvider = Provider((ref) => BookingRepository());

final userBookingsProvider = FutureProvider<List<BookingModel>>((ref) async {
  final repository = ref.watch(bookingRepositoryProvider);
  final user = ref.watch(userProvider);
  if (user == null) return [];
  return repository.getUserBookings(user.id);
});
