import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/services/supabase_service.dart';
import '../../../shared/models/turf_model.dart';
import '../../../shared/models/booking_model.dart';

class TurfRepository {
  final _client = SupabaseService.client;

  Future<List<TurfModel>> getArenas() async {
    try {
      // Fetch arenas joined with slots to get the minimum price
      final response = await _client
          .from('arenas')
          .select('*, arena_slots(price)');

      final List<dynamic> data = response as List<dynamic>;
      return data.map((json) {
        final slots = json['arena_slots'] as List<dynamic>?;
        double minPrice = 0;
        if (slots != null && slots.isNotEmpty) {
          minPrice = slots
              .map((s) => (s['price'] as num).toDouble())
              .reduce((a, b) => a < b ? a : b);
        }

        // Map PostGIS point to lat/lng
        // Supabase returns geography as a string or object depending on settings
        // Usually it's GeoJSON or WKT. If it's a string like "POINT(lng lat)"
        final location = json['location'];
        double lat = 0, lng = 0;
        if (location is String) {
          final parts = location.replaceAll('POINT(', '').replaceAll(')', '').split(' ');
          if (parts.length == 2) {
            lng = double.tryParse(parts[0]) ?? 0;
            lat = double.tryParse(parts[1]) ?? 0;
          }
        }

        return TurfModel(
          id: json['id'],
          name: json['name'],
          description: json['description'] ?? '',
          address: json['address'],
          city: 'Mumbai', // Default or parse from address
          latitude: lat,
          longitude: lng,
          sports: (json['sports'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? ['Football'],
          images: (json['images'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
          amenities: (json['amenities'] as List<dynamic>?)
                  ?.map((e) => AmenityModel(name: e.toString(), icon: '✓'))
                  .toList() ??
              [],
          pricePerHour: minPrice,
          rating: 4.5, // Mock for now if not in DB
          reviewCount: 10,
          openTime: '06:00',
          closeTime: '23:00',
          ownerId: json['owner_id'] ?? '',
        );
      }).toList();
    } catch (e) {
      print('Error fetching arenas: $e');
      return [];
    }
  }

  Future<TurfModel?> getArenaById(String id) async {
    try {
      final response = await _client
          .from('arenas')
          .select('*, arena_slots(price)')
          .eq('id', id)
          .single();

      if (response == null) return null;

      final slots = response['arena_slots'] as List<dynamic>?;
      double minPrice = 0;
      if (slots != null && slots.isNotEmpty) {
        minPrice = slots
            .map((s) => (s['price'] as num).toDouble())
            .reduce((a, b) => a < b ? a : b);
      }

      final location = response['location'];
      double lat = 0, lng = 0;
      if (location is String) {
        final parts = location.replaceAll('POINT(', '').replaceAll(')', '').split(' ');
        if (parts.length == 2) {
          lng = double.tryParse(parts[0]) ?? 0;
          lat = double.tryParse(parts[1]) ?? 0;
        }
      }

      return TurfModel(
        id: response['id'],
        name: response['name'],
        description: response['description'] ?? '',
        address: response['address'],
        city: 'Mumbai',
        latitude: lat,
        longitude: lng,
        sports: (response['sports'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? ['Football'],
        images: (response['images'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
        amenities: (response['amenities'] as List<dynamic>?)
                ?.map((e) => AmenityModel(name: e.toString(), icon: '✓'))
                .toList() ??
            [],
        pricePerHour: minPrice,
        rating: 4.5,
        reviewCount: 10,
        openTime: '06:00',
        closeTime: '23:00',
        ownerId: response['owner_id'] ?? '',
      );
    } catch (e) {
      print('Error fetching arena by id: $e');
      return null;
    }
  }

  Future<List<SlotModel>> getAvailableSlots(String arenaId, DateTime date) async {
    try {
      final startOfDay = DateTime(date.year, date.month, date.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));

      final response = await _client
          .from('arena_slots')
          .select('*, bookings(id)')
          .eq('arena_id', arenaId)
          .gte('start_time', startOfDay.toIso8601String())
          .lt('start_time', endOfDay.toIso8601String());

      if (response == null) return [];

      final List<dynamic> data = response as List<dynamic>;
      return data.map((json) {
        final bookings = json['bookings'] as List<dynamic>?;
        final isBooked = bookings != null && bookings.isNotEmpty;

        return SlotModel(
          id: json['id'],
          turfId: json['arena_id'],
          date: DateTime.parse(json['start_time']),
          startTime: (json['start_time'] as String).substring(11, 16),
          endTime: (json['end_time'] as String).substring(11, 16),
          price: (json['price'] as num).toDouble(),
          isAvailable: !isBooked,
        );
      }).toList();
    } catch (e) {
      print('Error fetching available slots: $e');
      return [];
    }
  }
}
