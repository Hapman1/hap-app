import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Load environment variables
  await dotenv.load(fileName: ".env");
  
  // Initialize Supabase
  await Supabase.initialize(
    url: dotenv.env['SUPABASE_PROJECT_URL']!,
    anonKey: dotenv.env['SUPABASE_ANON_PUBLIC_KEY']!,
  );
  
  runApp(const ProviderScope(child: HapmasentApp()));
}

class HapmasentApp extends ConsumerStatefulWidget {
  const HapmasentApp({super.key});

  @override
  ConsumerState<HapmasentApp> createState() => _HapmasentAppState();
}

class _HapmasentAppState extends ConsumerState<HapmasentApp> {
  @override
  void initState() {
    super.initState();
    
    // Listen to auth state changes for password recovery
    Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      final event = data.event;
      if (event == AuthChangeEvent.passwordRecovery) {
        // Navigate to reset password page
        AppRouter.router.go('/reset-password');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Hapmasent Investment',
      theme: AppTheme.lightTheme,
      routerConfig: AppRouter.router,
      debugShowCheckedModeBanner: false,
    );
  }
}