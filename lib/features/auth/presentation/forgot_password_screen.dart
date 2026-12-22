import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/router/app_router.dart';
import '../data/auth_repository.dart';
import 'sign_up_screen.dart' show validateEmail, validatePassword;

/// Two steps: (1) email → Supabase sends a 6-digit code,
/// (2) code + new password → signed in with the new password.
/// A code avoids setting up deep links for the reset link.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _code = TextEditingController();
  final _password = TextEditingController();
  bool _codeSent = false;
  bool _loading = false;

  @override
  void dispose() {
    for (final c in [_email, _code, _password]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final repo = ref.read(authRepositoryProvider);
    setState(() => _loading = true);
    try {
      if (!_codeSent) {
        await repo.sendPasswordResetCode(_email.text.trim());
        setState(() => _codeSent = true);
        _toast('ส่งรหัสไปที่อีเมลแล้ว');
      } else {
        await repo.resetPassword(
          email: _email.text.trim(),
          code: _code.text.trim(),
          newPassword: _password.text,
        );
        _toast('เปลี่ยนรหัสผ่านเรียบร้อย');
        if (mounted) context.go(Routes.home);
      }
    } on AuthException catch (e) {
      _toast(e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ลืมรหัสผ่าน')),
      body: SafeArea(
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(28),
            children: [
              Text(
                _codeSent
                    ? 'ใส่รหัส 6 หลักจากอีเมล และตั้งรหัสผ่านใหม่'
                    : 'ใส่อีเมลที่ใช้สมัคร เราจะส่งรหัสสำหรับตั้งรหัสผ่านใหม่ให้',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _email,
                enabled: !_codeSent,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email'),
                validator: validateEmail,
              ),
              if (_codeSent) ...[
                const SizedBox(height: 16),
                TextFormField(
                  controller: _code,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'รหัสจากอีเมล'),
                  validator: (v) => (v == null || v.trim().length < 6)
                      ? 'รหัสไม่ครบ'
                      : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _password,
                  obscureText: true,
                  decoration:
                      const InputDecoration(labelText: 'Password ใหม่'),
                  validator: validatePassword,
                ),
              ],
              const SizedBox(height: 32),
              Center(
                child: ElevatedButton(
                  onPressed: _loading ? null : _submit,
                  child: _loading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : Text(_codeSent ? 'ตั้งรหัสผ่านใหม่' : 'ส่งรหัส'),
                ),
              ),
              if (_codeSent)
                Center(
                  child: TextButton(
                    onPressed: _loading
                        ? null
                        : () => setState(() => _codeSent = false),
                    child: const Text('เปลี่ยนอีเมล / ส่งรหัสใหม่'),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
