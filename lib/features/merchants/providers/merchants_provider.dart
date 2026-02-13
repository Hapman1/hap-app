import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/models/merchant_model.dart';
import '../../../core/services/merchants_service.dart';

// Provider for fetching all merchants
final merchantsProvider = FutureProvider<List<MerchantModel>>((ref) async {
  return await MerchantsService.getMerchants();
});

// Provider for merchants by tier ID
final merchantsByTierProvider = FutureProvider.family<List<MerchantModel>, String>((ref, tierId) async {
  return await MerchantsService.getMerchantsForTier(tierId);
});

// Provider for merchant statistics
final merchantStatsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  return await MerchantsService.getMerchantStats();
});

// Provider for a specific merchant by ID
final merchantByIdProvider = FutureProvider.family<MerchantModel?, String>((ref, merchantId) async {
  return await MerchantsService.getMerchantById(merchantId);
});

// Provider for merchants with tier information
final merchantsWithTierInfoProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  return await MerchantsService.getMerchantsWithTierInfo();
});

// State notifier for managing merchants state with refresh capability
class MerchantsNotifier extends StateNotifier<AsyncValue<List<MerchantModel>>> {
  MerchantsNotifier() : super(const AsyncValue.loading()) {
    loadMerchants();
  }

  Future<void> loadMerchants() async {
    state = const AsyncValue.loading();
    try {
      final merchants = await MerchantsService.getMerchants();
      state = AsyncValue.data(merchants);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> refreshMerchants() async {
    await loadMerchants();
  }
}

// State notifier for merchants by tier
class MerchantsByTierNotifier extends StateNotifier<AsyncValue<List<MerchantModel>>> {
  final String tierId;
  
  MerchantsByTierNotifier(this.tierId) : super(const AsyncValue.loading()) {
    loadMerchantsForTier();
  }

  Future<void> loadMerchantsForTier() async {
    state = const AsyncValue.loading();
    try {
      final merchants = await MerchantsService.getMerchantsForTier(tierId);
      state = AsyncValue.data(merchants);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> refreshMerchants() async {
    await loadMerchantsForTier();
  }
}

// Provider for the merchants notifier
final merchantsNotifierProvider = StateNotifierProvider<MerchantsNotifier, AsyncValue<List<MerchantModel>>>((ref) {
  return MerchantsNotifier();
});

// Provider factory for merchants by tier notifier
final merchantsByTierNotifierProvider = StateNotifierProvider.family<MerchantsByTierNotifier, AsyncValue<List<MerchantModel>>, String>((ref, tierId) {
  return MerchantsByTierNotifier(tierId);
});

// Helper provider to check if merchants are loading
final merchantsLoadingProvider = Provider<bool>((ref) {
  final merchantsState = ref.watch(merchantsNotifierProvider);
  return merchantsState.isLoading;
});

// Helper provider to get error message if any
final merchantsErrorProvider = Provider<String?>((ref) {
  final merchantsState = ref.watch(merchantsNotifierProvider);
  return merchantsState.hasError ? merchantsState.error.toString() : null;
});