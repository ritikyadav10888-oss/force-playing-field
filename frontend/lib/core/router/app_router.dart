import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:turf_booking_app/features/splash/splash_screen.dart';
import 'package:turf_booking_app/features/onboarding/onboarding_screen.dart';
import 'package:turf_booking_app/features/auth/screens/login_screen.dart';
import 'package:turf_booking_app/features/auth/screens/signup_screen.dart';
import 'package:turf_booking_app/features/auth/screens/forgot_password_screen.dart';
import 'package:turf_booking_app/features/auth/screens/update_password_screen.dart';
import 'package:turf_booking_app/features/home/screens/home_screen.dart';
import 'package:turf_booking_app/features/home/screens/search_screen.dart';
import 'package:turf_booking_app/features/turf/screens/turf_detail_screen.dart';
import 'package:turf_booking_app/features/turf/screens/slot_picker_screen.dart';
import 'package:turf_booking_app/features/booking/screens/booking_summary_screen.dart';
import 'package:turf_booking_app/features/booking/screens/payment_screen.dart';
import 'package:turf_booking_app/features/booking/screens/booking_confirmation_screen.dart';
import 'package:turf_booking_app/features/booking/screens/my_bookings_screen.dart';
import 'package:turf_booking_app/features/booking/screens/booking_detail_screen.dart';
import 'package:turf_booking_app/features/profile/screens/profile_screen.dart';
import 'package:turf_booking_app/features/profile/screens/edit_profile_screen.dart';
import 'package:turf_booking_app/features/notifications/screens/notifications_screen.dart';
import 'package:turf_booking_app/features/admin/screens/admin_dashboard_screen.dart';
import 'package:turf_booking_app/features/admin/screens/admin_turf_list_screen.dart';
import 'package:turf_booking_app/features/admin/screens/admin_booking_list_screen.dart';
import 'package:turf_booking_app/features/admin/screens/admin_user_list_screen.dart';
import 'package:turf_booking_app/features/support/screens/help_support_screen.dart';
import 'package:turf_booking_app/features/support/screens/terms_service_screen.dart';
import 'package:turf_booking_app/features/support/screens/privacy_policy_screen.dart';
import 'package:turf_booking_app/shared/widgets/app_scaffold.dart';
import 'package:turf_booking_app/features/auth/providers/auth_provider.dart';
import 'package:turf_booking_app/features/profile/providers/profile_provider.dart';
import 'dart:async';

// Helper class to convert a Stream into a Listenable for GoRouter
class GoRouterRefreshStream extends ChangeNotifier {
  late final StreamSubscription<dynamic> _subscription;

  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}


class AppRoutes {
  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String forgotPassword = '/forgot-password';
  static const String home = '/home';
  static const String search = '/search';
  static const String turfDetail = '/turf/:id';
  static const String slotPicker = '/turf/:id/slots';
  static const String bookingSummary = '/booking/summary';
  static const String payment = '/booking/payment';
  static const String bookingConfirmation = '/booking/confirmation';
  static const String myBookings = '/my-bookings';
  static const String bookingDetail = '/booking/:id';
  static const String profile = '/profile';
  static const String editProfile = '/profile/edit';
  static const String notifications = '/notifications';
  static const String updatePassword = '/update-password';
  static const String admin = '/admin';
  static const String adminTurfs = '/admin/turfs';
  static const String adminBookings = '/admin/bookings';
  static const String adminUsers = '/admin/users';
  static const String helpSupport = '/support';
  static const String termsService = '/terms';
  static const String privacyPolicy = '/privacy';
}

final _navigatorKey = GlobalKey<NavigatorState>();

class RouterListenable extends ChangeNotifier {
  RouterListenable();
  void notify() => notifyListeners();
}

final routerListenableProvider = Provider<Listenable>((ref) {
  final listenable = RouterListenable();
  
  // We notify GoRouter whenever auth state, admin state OR profile state changes.
  ref.listen(authStateProvider, (_, __) => listenable.notify());
  ref.listen(isAdminProvider, (_, __) => listenable.notify());
  ref.listen(profileProvider, (_, __) => listenable.notify());
  
  return listenable;
});

final routerProvider = Provider<GoRouter>((ref) {
  final listenable = ref.watch(routerListenableProvider);

  return GoRouter(
    navigatorKey: _navigatorKey,
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: false,
    refreshListenable: listenable,
    redirect: (context, state) {
      final authState = ref.read(authStateProvider);
      final user = ref.read(userProvider);
      final isAdmin = ref.read(isAdminProvider);
      final profileLoading = ref.read(profileProvider).isLoading;
      
      // 0. Wait for initial auth state to be loaded from Supabase storage.
      // This prevents the "reload -> login" redirect while session is still loading.
      final matchedLocation = state.matchedLocation;
      final isPublicRoute = matchedLocation == AppRoutes.login || 
                        matchedLocation == AppRoutes.signup ||
                        matchedLocation == AppRoutes.splash ||
                        matchedLocation == AppRoutes.onboarding ||
                        matchedLocation == AppRoutes.forgotPassword ||
                        matchedLocation == AppRoutes.updatePassword ||
                        matchedLocation == AppRoutes.termsService ||
                        matchedLocation == AppRoutes.privacyPolicy ||
                        matchedLocation == AppRoutes.helpSupport;

      // 0. Wait for initial auth state to be loaded from Supabase storage.
      // This prevents the "reload -> login" redirect while session is still loading.
      if (authState.isLoading) {
        // If we are on a public route, stay there even while loading.
        if (isPublicRoute) return null;
        // Otherwise, stay on current (likely splash)
        return null;
      }

      // Handle unauthenticated state
      if (user == null) {
        if (!isPublicRoute) {
          return AppRoutes.login;
        }
        // If we are at root or splash, we decide where to go
        if (matchedLocation == '/' || matchedLocation == AppRoutes.splash) {
          return AppRoutes.onboarding;
        }
        return null;
      }

      // 1. Wait for profile to load before making any role-based redirection decisions.
      // This prevents flickering between /home and /admin.
      if (profileLoading) {
        // If we are already on a "logging in" or splash screen, stay there.
        if (isPublicRoute) return null;
        // Otherwise, we might want to stay put or show a loading state.
        return null; 
      }

      // Handle authenticated state redirect from login/signup/splash/etc.
      // But EXEMPT updatePassword otherwise the user can't actually change it!
      if (isPublicRoute && 
          matchedLocation != AppRoutes.splash && 
          matchedLocation != AppRoutes.updatePassword &&
          matchedLocation != AppRoutes.termsService &&
          matchedLocation != AppRoutes.privacyPolicy &&
          matchedLocation != AppRoutes.helpSupport) {
        return isAdmin ? AppRoutes.admin : AppRoutes.home;
      }

      // Protect Admin routes: Non-admins cannot enter /admin
      if (matchedLocation.startsWith('/admin') && !isAdmin) {
        return AppRoutes.login;
      }

      // Protect User routes: Admins stay in /admin (except for shared sub-routes if any)
      final userRoutes = [AppRoutes.home, AppRoutes.myBookings, AppRoutes.search, AppRoutes.turfDetail];
      final isUserRoute = userRoutes.any((r) => matchedLocation.startsWith(r.replaceAll('/:id', '')));
      
      if (isUserRoute && isAdmin) {
        return AppRoutes.admin;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        redirect: (_, __) => AppRoutes.splash,
      ),
      GoRoute(
        path: AppRoutes.splash,
        pageBuilder: (context, state) => _buildFadeTransition(
          state,
          const SplashScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        pageBuilder: (context, state) => _buildSlideTransition(
          state,
          const OnboardingScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.login,
        pageBuilder: (context, state) => _buildSlideTransition(
          state,
          const LoginScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.signup,
        pageBuilder: (context, state) => _buildSlideTransition(
          state,
          const SignupScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        pageBuilder: (context, state) => _buildSlideTransition(
          state,
          const ForgotPasswordScreen(),
        ),
      ),
      // Main shell with bottom navigation
      ShellRoute(
        builder: (context, state, child) => AppScaffold(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.home,
            pageBuilder: (context, state) => _buildFadeTransition(
              state,
              const HomeScreen(),
            ),
          ),
          GoRoute(
            path: AppRoutes.myBookings,
            pageBuilder: (context, state) => _buildFadeTransition(
              state,
              const MyBookingsScreen(),
            ),
          ),
          GoRoute(
            path: AppRoutes.profile,
            pageBuilder: (context, state) => _buildFadeTransition(
              state,
              const ProfileScreen(),
            ),
          ),
          GoRoute(
            path: AppRoutes.notifications,
            pageBuilder: (context, state) => _buildFadeTransition(
              state,
              const NotificationsScreen(),
            ),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.search,
        pageBuilder: (context, state) => _buildSlideTransition(
          state,
          const SearchScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.turfDetail,
        pageBuilder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return _buildSlideTransition(
            state,
            TurfDetailScreen(turfId: id),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.slotPicker,
        pageBuilder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return _buildSlideTransition(
            state,
            SlotPickerScreen(turfId: id),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.bookingSummary,
        pageBuilder: (context, state) => _buildSlideTransition(
          state,
          BookingSummaryScreen(data: state.extra as Map<String, dynamic>? ?? {}),
        ),
      ),
      GoRoute(
        path: AppRoutes.payment,
        pageBuilder: (context, state) => _buildSlideTransition(
          state,
          PaymentScreen(data: state.extra as Map<String, dynamic>? ?? {}),
        ),
      ),
      GoRoute(
        path: AppRoutes.bookingConfirmation,
        pageBuilder: (context, state) => _buildSlideTransition(
          state,
          BookingConfirmationScreen(
            bookingId: state.extra as String? ?? '',
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.bookingDetail,
        pageBuilder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return _buildSlideTransition(
            state,
            BookingDetailScreen(bookingId: id),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.editProfile,
        pageBuilder: (context, state) => _buildSlideTransition(
          state,
          const EditProfileScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.updatePassword,
        pageBuilder: (context, state) => _buildSlideTransition(
          state,
          const UpdatePasswordScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.admin,
        pageBuilder: (context, state) => _buildFadeTransition(
          state,
          const AdminDashboardScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.adminTurfs,
        pageBuilder: (context, state) => _buildFadeTransition(
          state,
          const AdminTurfListScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.adminBookings,
        pageBuilder: (context, state) => _buildFadeTransition(
          state,
          const AdminBookingListScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.adminUsers,
        pageBuilder: (context, state) => _buildFadeTransition(
          state,
          const AdminUserListScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.helpSupport,
        pageBuilder: (context, state) => _buildSlideTransition(
          state,
          const HelpSupportScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.termsService,
        pageBuilder: (context, state) => _buildSlideTransition(
          state,
          const TermsServiceScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.privacyPolicy,
        pageBuilder: (context, state) => _buildSlideTransition(
          state,
          const PrivacyPolicyScreen(),
        ),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      backgroundColor: const Color(0xFF080C10),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('404', style: TextStyle(fontSize: 72, fontWeight: FontWeight.w800, color: Color(0xFF00E676))),
            const SizedBox(height: 8),
            Text(state.error?.message ?? 'Page not found', style: const TextStyle(color: Color(0xFF8899AA))),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go(AppRoutes.home),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    ),
  );
});

CustomTransitionPage _buildFadeTransition(GoRouterState state, Widget child) {
  return CustomTransitionPage(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 400),
    transitionsBuilder: (context, animation, _, c) {
      return FadeTransition(opacity: animation, child: c);
    },
  );
}

CustomTransitionPage _buildSlideTransition(GoRouterState state, Widget child) {
  return CustomTransitionPage(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 350),
    transitionsBuilder: (context, animation, secondaryAnimation, c) {
      final tween = Tween(
        begin: const Offset(1.0, 0.0),
        end: Offset.zero,
      ).chain(CurveTween(curve: Curves.easeOutCubic));
      return SlideTransition(
        position: animation.drive(tween),
        child: c,
      );
    },
  );
}
