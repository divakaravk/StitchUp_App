import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../network/network_service.dart';

/// Network service provider
final networkServiceProvider = Provider<NetworkService>((ref) {
  return NetworkService();
});

/// Connectivity state provider - checks actual internet connection
final connectivityProvider = StreamProvider<bool>((ref) {
  final networkService = ref.watch(networkServiceProvider);
  return networkService.onConnectivityChanged;
});

/// One-time connectivity check provider
final hasConnectionProvider = FutureProvider<bool>((ref) async {
  final networkService = ref.watch(networkServiceProvider);
  return await networkService.hasConnection();
});
