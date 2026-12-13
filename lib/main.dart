import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/config/env.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (Env.isConfigured) {
    await Supabase.initialize(
      url: Env.supabaseUrl,
      anonKey: Env.supabaseAnonKey,
    );
  } else {
    debugPrint(
      'Supabase keys missing: run with --dart-define-from-file=env.json. '
      'The UI still runs so you can build screens first.',
    );
  }

  runApp(const ProviderScope(child: FitBuddyApp()));
}
