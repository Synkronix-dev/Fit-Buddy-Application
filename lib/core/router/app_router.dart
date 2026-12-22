import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/auth/data/auth_repository.dart';
import '../../features/auth/presentation/forgot_password_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/sign_up_screen.dart';
import '../../features/chat/presentation/chat_list_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/map/presentation/map_screen.dart';
import '../../features/matching/presentation/select_sport_screen.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/points/presentation/redeem_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/trade/presentation/trade_screen.dart';
import '../../shared/widgets/main_shell.dart';
import '../config/env.dart';

class Routes {
  static const login = '/login';
  static const signUp = '/sign-up';
  static const forgotPassword = '/forgot-password';
  static const onboarding = '/onboarding';
  static const home = '/home';
  static const map = '/map';
  static const chat = '/chat';
  static const trade = '/trade';
  static const profile = '/profile';
  static const sports = '/home/sports';
  static const redeem = '/home/redeem';
}

final routerProvider = Provider<GoRouter>((ref) {
  final authRefresh = _AuthRefresh();
  ref.onDispose(authRefresh.dispose);
  final auth = ref.read(authRepositoryProvider);

  return GoRouter(
    initialLocation: Routes.home,
    refreshListenable: authRefresh,
    redirect: (context, state) {
      // Without Supabase keys we skip auth so screens can be built first.
      if (!Env.isConfigured) return null;

      final loc = state.matchedLocation;
      // Open signed in or out: the reset code signs the user in before
      // the new password is saved.
      if (loc == Routes.forgotPassword) return null;

      final loggedIn = auth.currentUser != null;
      final onAuthPage = loc == Routes.login || loc == Routes.signUp;

      if (!loggedIn) return onAuthPage ? null : Routes.login;
      if (!auth.hasOnboarded) {
        return loc == Routes.onboarding ? null : Routes.onboarding;
      }
      if (onAuthPage || loc == Routes.onboarding) return Routes.home;
      return null;
    },
    routes: [
      GoRoute(path: Routes.login, builder: (_, __) => const LoginScreen()),
      GoRoute(path: Routes.signUp, builder: (_, __) => const SignUpScreen()),
      GoRoute(
        path: Routes.forgotPassword,
        builder: (_, __) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: Routes.onboarding,
        builder: (_, __) => const OnboardingScreen(),
      ),

      // Bottom nav from the Figma main page: map, chat, home, trade, profile
      StatefulShellRoute.indexedStack(
        builder: (_, __, shell) => MainShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(path: Routes.map, builder: (_, __) => const MapScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
                path: Routes.chat, builder: (_, __) => const ChatListScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.home,
              builder: (_, __) => const HomeScreen(),
              routes: [
                GoRoute(
                  path: 'sports',
                  builder: (_, __) => const SelectSportScreen(),
                ),
                GoRoute(
                  path: 'redeem',
                  builder: (_, __) => const RedeemScreen(),
                ),
              ],
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
                path: Routes.trade, builder: (_, __) => const TradeScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
                path: Routes.profile,
                builder: (_, __) => const ProfileScreen()),
          ]),
        ],
      ),
    ],
  );
});

/// Re-runs the router redirect whenever the user logs in or out.
class _AuthRefresh extends ChangeNotifier {
  _AuthRefresh() {
    if (Env.isConfigured) {
      _sub = Supabase.instance.client.auth.onAuthStateChange
          .listen((_) => notifyListeners());
    }
  }

  StreamSubscription<AuthState>? _sub;

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
