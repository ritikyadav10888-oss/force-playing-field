import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/providers/auth_provider.dart';
import '../../../core/services/supabase_service.dart';

/// Base profile provider fetching the logged-in user's profile
final profileProvider = FutureProvider<Map<String, dynamic>?>((ref) async {
  final user = ref.watch(userProvider);
  if (user == null) return null;

  try {
    final response = await SupabaseService.client
        .from('profiles')
        .select()
        .eq('id', user.id)
        .single();
    return response;
  } catch (e) {
    return null;
  }
});

/// Specialized provider for User-specific profile data (e.g., loyalty points)
final userProfileProvider = Provider<AsyncValue<Map<String, dynamic>?>>((ref) {
  final profile = ref.watch(profileProvider);
  return profile;
});

/// Specialized provider for Admin-specific profile data
final adminProfileProvider = Provider<AsyncValue<Map<String, dynamic>?>>((ref) {
  final profile = ref.watch(profileProvider);
  final isAdmin = ref.watch(isAdminProvider);
  
  if (!isAdmin) return const AsyncValue.data(null);
  return profile;
});
