import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/env.dart';
import '../../../core/router/app_router.dart';

final authRepositoryProvider = Provider<AuthRepository>((_) => AuthRepository());

/// All Supabase Auth calls live here so screens stay UI-only.
///
/// Without Supabase keys (dev mode) every call succeeds without doing
/// anything, so the screens can still be clicked through.
class AuthRepository {
  GoTrueClient get _auth => Supabase.instance.client.auth;

  User? get currentUser => Env.isConfigured ? _auth.currentUser : null;

  /// True once the user finished the onboarding questions. Stored in the
  /// user's metadata so the router can read it without a database query.
  bool get hasOnboarded => currentUser?.userMetadata?['onboarded'] == true;

  Future<void> signIn({required String email, required String password}) async {
    if (!Env.isConfigured) return;
    await _auth.signInWithPassword(email: email, password: password);
  }

  /// Returns true when the user is signed in right away, false when
  /// Supabase is waiting for them to confirm their email first.
  Future<bool> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    if (!Env.isConfigured) return true;
    final res = await _auth.signUp(
      email: email,
      password: password,
      // Copied into profiles.display_name by the handle_new_user trigger
      data: {'display_name': displayName},
    );
    return res.session != null;
  }

  /// Emails a 6-digit recovery code (the "Reset Password" email template
  /// must contain {{ .Token }}; see README).
  Future<void> sendPasswordResetCode(String email) async {
    if (!Env.isConfigured) return;
    await _auth.resetPasswordForEmail(email);
  }

  /// Signs in with the recovery code, then sets the new password.
  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    if (!Env.isConfigured) return;
    await _auth.verifyOTP(email: email, token: code, type: OtpType.recovery);
    await _auth.updateUser(UserAttributes(password: newPassword));
  }

  Future<void> markOnboarded() async {
    if (!Env.isConfigured) return;
    await _auth.updateUser(UserAttributes(data: {'onboarded': true}));
  }

  Future<void> signOut() async {
    if (!Env.isConfigured) return;
    await _auth.signOut();
  }
}

/// Log out button handler shared by screens. With Supabase the router
/// redirect moves to login on sign out; in dev mode there is no session,
/// so go there directly.
Future<void> logOut(BuildContext context, WidgetRef ref) async {
  await ref.read(authRepositoryProvider).signOut();
  if (!Env.isConfigured && context.mounted) context.go(Routes.login);
}
