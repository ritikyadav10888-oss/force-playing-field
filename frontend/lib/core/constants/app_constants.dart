/// App-wide constants
class AppConstants {
  AppConstants._();

  static const String appName = 'Force Playing Field';
  static const String appTagLine = 'Book. Play. Win.';

  // API
  static const String baseUrl = String.fromEnvironment(
    'BASE_URL',
    defaultValue: 'http://localhost:3000',
  );

  // Storage Keys
  static const String authTokenKey = 'auth_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userIdKey = 'user_id';
  static const String onboardingCompleteKey = 'onboarding_complete';
  static const String themeKey = 'theme_mode';

  // Timeouts
  static const int connectTimeout = 30000;
  static const int receiveTimeout = 30000;

  // Pagination
  static const int pageSize = 10;

  // Sports
  static const List<String> sports = [
    'Football',
    'Cricket',
    'Basketball',
    'Badminton',
    'Tennis',
    'Volleyball',
    'Hockey',
    'Kabaddi',
  ];

  // Sport Icons (emoji fallback)
  static const Map<String, String> sportEmojis = {
    'Football': '⚽',
    'Cricket': '🏏',
    'Basketball': '🏀',
    'Badminton': '🏸',
    'Tennis': '🎾',
    'Volleyball': '🏐',
    'Hockey': '🏑',
    'Kabaddi': '🤼',
  };

  // Slot durations in minutes
  static const List<int> slotDurations = [30, 60, 90, 120];

  // Razorpay
  static const String razorpayKey = String.fromEnvironment(
    'RAZORPAY_KEY',
    defaultValue: 'rzp_test_placeholder',
  );
}
