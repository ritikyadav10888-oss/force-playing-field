import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/supabase_service.dart';
import '../../../shared/models/booking_model.dart';
import '../../auth/providers/auth_provider.dart';

class BookingRepository {
  final _client = SupabaseService.client;

  Future<List<BookingModel>> getUserBookings(String userId) async {
    try {
      final response = await _client
          .from('bookings')
          .select('*, arena_slots(*, arenas(*))')
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      final List<dynamic> data = response as List<dynamic>;
      return data.map((json) {
        final slot = json['arena_slots'];
        final arena = slot['arenas'];
        
        return BookingModel(
          id: json['id'],
          userId: json['user_id'],
          turfId: arena['id'],
          turfName: arena['name'],
          turfImage: (arena['images'] as List<dynamic>?)?.first ?? '',
          turfAddress: arena['address'],
          date: DateTime.parse(slot['start_time']),
          startTime: (slot['start_time'] as String).substring(11, 16),
          endTime: (slot['end_time'] as String).substring(11, 16),
          sports: (arena['sports'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? ['Football'],
          totalAmount: (json['total_price'] as num).toDouble(),
          status: BookingStatus.values.firstWhere(
            (e) => e.name == json['status'],
            orElse: () => BookingStatus.pending,
          ),
          paymentId: json['payment_id'],
          paymentMethod: 'Online',
          qrCode: 'booking_${json['id']}',
          createdAt: DateTime.parse(json['created_at']),
        );
      }).toList();
    } catch (e) {
      print('Error fetching user bookings: $e');
      return [];
    }
  }

  Future<String?> createBooking({
    required String userId,
    required String slotId,
    required double totalPrice,
    String? paymentId,
  }) async {
    try {
      final response = await _client.from('bookings').insert({
        'user_id': userId,
        'slot_id': slotId,
        'total_price': totalPrice,
        'status': 'confirmed',
        'payment_id': paymentId ?? 'mock_pay_${DateTime.now().millisecondsSinceEpoch}',
      }).select('id').single();

      return response['id'] as String;
    } catch (e) {
      print('Error creating booking: $e');
      return null;
    }
  }
}

final bookingRepositoryProvider = Provider<BookingRepository>((ref) => BookingRepository());

final myBookingsProvider = FutureProvider<List<BookingModel>>((ref) {
  final user = ref.watch(userProvider);
  if (user == null) return Future.value([]);
  return ref.watch(bookingRepositoryProvider).getUserBookings(user.id);
});
