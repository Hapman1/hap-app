import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/models/tier_model.dart';
import '../../../core/services/tiers_service.dart';

// Provider for fetching all tiers
final tiersProvider = FutureProvider<List<TierModel>>((ref) async {
  return await TiersService.getTiers();
});

// Provider for tier statistics
final tierStatsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  return await TiersService.getTierStats();
});

// Provider for open tiers only
final openTiersProvider = FutureProvider<List<TierModel>>((ref) async {
  return await TiersService.getOpenTiers();
});

// Provider for upcoming tiers only
final upcomingTiersProvider = FutureProvider<List<TierModel>>((ref) async {
  return await TiersService.getUpcomingTiers();
});

// Provider for a specific tier by ID
final tierByIdProvider = FutureProvider.family<TierModel?, String>((ref, tierId) async {
  return await TiersService.getTierById(tierId);
});

// State notifier for managing tiers state with refresh capability
class TiersNotifier extends StateNotifier<AsyncValue<List<TierModel>>> {
  TiersNotifier() : super(const AsyncValue.loading()) {
    loadTiers();
  }

  Future<void> loadTiers() async {
    state = const AsyncValue.loading();
    try {
      final tiers = await TiersService.getTiers();
      state = AsyncValue.data(tiers);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> refreshTiers() async {
    await loadTiers();
  }

  Future<void> updateTierSlots(String tierId, int newAvailableSlots) async {
    try {
      await TiersService.updateAvailableSlots(tierId, newAvailableSlots);
      await refreshTiers(); // Refresh the data after update
    } catch (error) {
      // Handle error appropriately
      rethrow;
    }
  }
}

// Provider for the tiers notifier
final tiersNotifierProvider = StateNotifierProvider<TiersNotifier, AsyncValue<List<TierModel>>>((ref) {
  return TiersNotifier();
});

// Helper provider to check if tiers are loading
final tiersLoadingProvider = Provider<bool>((ref) {
  final tiersState = ref.watch(tiersNotifierProvider);
  return tiersState.isLoading;
});

// Helper provider to get error message if any
final tiersErrorProvider = Provider<String?>((ref) {
  final tiersState = ref.watch(tiersNotifierProvider);
  return tiersState.hasError ? tiersState.error.toString() : null;
});