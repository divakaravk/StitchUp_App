import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/config/app_config.dart';
import 'core/providers/settings_providers.dart';
import 'core/providers/supabase_provider.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/logger.dart';
import 'ui/screens/auth/login_screen.dart';
import 'ui/screens/home/home_screen.dart';

void main() async {
  AppLogger.i('🚀 Starting StitchUp application...');
  
  WidgetsFlutterBinding.ensureInitialized();
  AppLogger.d('✅ Flutter binding initialized');

  try {
    // Initialize Supabase
    AppLogger.i('🔐 Initializing Supabase...');
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      anonKey: AppConfig.supabaseAnonKey,
    );
    AppLogger.i('✅ Supabase initialized successfully');

    AppLogger.i('📱 Launching StitchUp app...');
    runApp(const ProviderScope(child: StitchUpApp()));
  } catch (e, stackTrace) {
    AppLogger.e('❌ Failed to initialize application', e, stackTrace);
    rethrow;
  }
}

class StitchUpApp extends ConsumerWidget {
  const StitchUpApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    AppLogger.d('🔨 Building StitchUpApp widget');
    
    final authState = ref.watch(authStateProvider);
    final settingsAsync = ref.watch(settingsNotifierProvider);
    
    // Log auth state changes
    authState.when(
      // Dart MCP Analysis Report:
      //
      // - `user` is likely nullable, usage of `${user.email}` may throw if `user` is not null but `user.email` is.
      // - If `user` type is not inferred to have `.email`, there could be a type error.
      // - If `user` is required to be non-null for `.email`, use `user?.email` or provide a fallback.
      // - No syntax issues found.

      data: (user) {
        if (user != null) {
          // If `email` property can be null, consider additional null check.
          AppLogger.i('👤 Auth state: Authenticated (${user.email ?? "unknown email"})');
        } else {
          AppLogger.i('👤 Auth state: Not authenticated');
        }
      },
      loading: () {
        AppLogger.d('⏳ Loading auth state...');
      },
      error: (error, stack) {
        AppLogger.e('❌ Auth state error', error, stack);
      },
    );

    // Log settings state
    settingsAsync.when(
      data: (settings) {
        AppLogger.d('⚙️ Settings loaded: darkMode=${settings?.darkMode ?? false}, primaryColor=${settings?.primaryColor ?? "default"}');
      },
      loading: () {
        AppLogger.d('⏳ Loading settings...');
      },
      error: (error, stack) {
        AppLogger.w('⚠️ Settings loading error, using defaults', error, stack);
      },
    );

    return MaterialApp(
      title: 'StitchUp',
      debugShowCheckedModeBanner: false,
      theme: settingsAsync.when(
        data: (settings) {
          final primaryColor = AppTheme.parseColor(settings?.primaryColor);
          AppLogger.d('🎨 Applying light theme');
          return AppTheme.lightTheme(primaryColor: primaryColor);
        },
        loading: () {
          AppLogger.d('🎨 Using default light theme (settings loading)');
          return AppTheme.lightTheme();
        },
        error: (error, stack) {
          AppLogger.w('⚠️ Using default light theme due to error', error, stack);
          return AppTheme.lightTheme();
        },
      ),
      darkTheme: settingsAsync.when(
        data: (settings) {
          final primaryColor = AppTheme.parseColor(settings?.primaryColor);
          AppLogger.d('🌙 Applying dark theme');
          return AppTheme.darkTheme(primaryColor: primaryColor);
        },
        loading: () {
          AppLogger.d('🌙 Using default dark theme (settings loading)');
          return AppTheme.darkTheme();
        },
        error: (error, stack) {
          AppLogger.w('⚠️ Using default dark theme due to error', error, stack);
          return AppTheme.darkTheme();
        },
      ),
      themeMode: settingsAsync.when(
        data: (settings) {
          final mode = settings?.darkMode == true ? ThemeMode.dark : ThemeMode.light;
          AppLogger.d('🌓 Theme mode: ${mode.name}');
          return mode;
        },
        loading: () {
          AppLogger.d('🌓 Theme mode: system (settings loading)');
          return ThemeMode.system;
        },
        error: (error, stack) {
          AppLogger.w('⚠️ Using system theme mode due to error', error, stack);
          return ThemeMode.system;
        },
      ),
      home: authState.when(
        data: (user) {
          if (user == null) {
            AppLogger.i('🔐 Navigating to LoginScreen');
            return const LoginScreen();
          } else {
            AppLogger.i('🏠 Navigating to HomeScreen');
            return const HomeScreen();
          }
        },
        loading: () {
          AppLogger.d('⏳ Showing loading indicator');
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        },
        error: (error, stack) {
          AppLogger.e('❌ Showing error screen', error, stack);
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Error: $error'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      AppLogger.i('🔄 Retry button pressed');
                      // Retry initialization
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
