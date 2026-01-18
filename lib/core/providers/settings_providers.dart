import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../../data/services/supabase_service.dart';
import '../../domain/models/settings.dart';
import 'supabase_provider.dart';

final settingsProvider = FutureProvider<AppSettings?>((ref) async {
  final service = ref.watch(supabaseServiceProvider);
  return await service.getSettings();
});

final settingsNotifierProvider =
    StateNotifierProvider<SettingsNotifier, AsyncValue<AppSettings?>>((ref) {
  final service = ref.watch(supabaseServiceProvider);
  return SettingsNotifier(service, ref);
});

final appVersionProvider = FutureProvider<String>((ref) async {
  final info = await PackageInfo.fromPlatform();
  return '${info.version}+${info.buildNumber}';
});

class SettingsNotifier extends StateNotifier<AsyncValue<AppSettings?>> {
  final SupabaseService _service;
  final Ref _ref;

  SettingsNotifier(this._service, this._ref) : super(const AsyncValue.loading()) {
    loadSettings();
  }

  Future<void> loadSettings() async {
    state = const AsyncValue.loading();
    try {
      final settings = await _service.getSettings();
      state = AsyncValue.data(settings);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> updateSettings(AppSettings settings) async {
    try {
      await _service.createOrUpdateSettings(settings);
      await loadSettings();
      _ref.invalidate(settingsProvider);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> updateDarkMode({
    required String userId,
    required bool isDarkMode,
  }) async {
    final current = state.value;
    final next = (current ?? AppSettings(userId: userId)).copyWith(
      darkMode: isDarkMode,
    );
    await updateSettings(next);
  }
}

