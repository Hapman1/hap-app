import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/merchant_model.dart';
import '../services/supabase_service.dart';

// Provider to fetch merchants for a specific tier
final merchantsForTierProvider = FutureProvider.family<List<MerchantModel>, String>((ref, tierId) async {
  try {
    final response = await SupabaseService.from('merchants')
        .select('*')
        .eq('tier_id', tierId)
        .eq('is_active', true)
        .order('display_order', ascending: true);

    return (response as List)
        .map((json) => MerchantModel.fromJson(json))
        .toList();
  } catch (e) {
    throw Exception('Failed to fetch merchants: $e');
  }
});

// Provider to fetch all active merchants
final allMerchantsProvider = FutureProvider<List<MerchantModel>>((ref) async {
  try {
    final response = await SupabaseService.from('merchants')
        .select('*')
        .eq('is_active', true)
        .order('display_order', ascending: true);

    return (response as List)
        .map((json) => MerchantModel.fromJson(json))
        .toList();
  } catch (e) {
    throw Exception('Failed to fetch merchants: $e');
  }
});

// Provider to fetch a single merchant by ID
final merchantByIdProvider = FutureProvider.family<MerchantModel?, String>((ref, merchantId) async {
  try {
    final response = await SupabaseService.from('merchants')
        .select('*')
        .eq('id', merchantId)
        .eq('is_active', true)
        .single();

    return MerchantModel.fromJson(response);
  } catch (e) {
    return null;
  }
});

// Simplified real-time provider for merchants (periodic refresh)
final realTimeMerchantsProvider = StreamProvider.family<List<MerchantModel>, String>((ref, tierId) {
  return Stream.periodic(const Duration(seconds: 30)).asyncMap((_) async {
    try {
      final response = await SupabaseService.from('merchants')
          .select('*')
          .eq('tier_id', tierId)
          .eq('is_active', true)
          .order('display_order', ascending: true);

      return (response as List)
          .map((json) => MerchantModel.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch merchants: $e');
    }
  });
});