import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static const String url = 'https://incunblsfdzgtfktkfpr.supabase.co';
  static const String anonKey = 'sb_publishable_jLr-Lm0HZrRrJaQX_BxQKw_BWl_OtZp';

  static Future<void> initialize() async {
    await Supabase.initialize(
      url: url,
      anonKey: anonKey,
    );
  }

  static SupabaseClient get client => Supabase.instance.client;
}
