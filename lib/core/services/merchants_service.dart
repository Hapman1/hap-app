import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/merchant_model.dart';

class MerchantsService {
  static final _supabase = Supabase.instance.client;

  /// Fetch all active merchants
  static Future<List<MerchantModel>> getMerchants() async {
    try {
      final response = await _supabase
          .from('merchants')
          .select('*')
          .eq('is_active', true)
          .order('display_order', ascending: true);

      return (response as List)
          .map((merchantData) => MerchantModel.fromJson(merchantData))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch merchants: $e');
    }
  }

  /// Fetch merchants for a specific tier
  static Future<List<MerchantModel>> getMerchantsForTier(String tierId) async {
    try {
      final response = await _supabase
          .from('merchants')
          .select('*')
          .eq('tier_id', tierId)
          .eq('is_active', true)
          .order('display_order', ascending: true);

      return (response as List)
          .map((merchantData) => MerchantModel.fromJson(merchantData))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch merchants for tier: $e');
    }
  }

  /// Fetch a specific merchant by ID
  static Future<MerchantModel?> getMerchantById(String merchantId) async {
    try {
      final response = await _supabase
          .from('merchants')
          .select('*')
          .eq('id', merchantId)
          .eq('is_active', true)
          .single();

      return MerchantModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  /// Get merchant statistics
  static Future<Map<String, dynamic>> getMerchantStats() async {
    try {
      final response = await _supabase
          .from('merchants')
          .select('*')
          .eq('is_active', true);

      final merchants = (response as List)
          .map((merchantData) => MerchantModel.fromJson(merchantData))
          .toList();

      // Group merchants by tier
      final Map<String, List<MerchantModel>> merchantsByTier = {};
      for (final merchant in merchants) {
        if (merchant.tierId != null) {
          merchantsByTier[merchant.tierId!] = 
              merchantsByTier[merchant.tierId!] ?? [];
          merchantsByTier[merchant.tierId!]!.add(merchant);
        }
      }

      return {
        'total_merchants': merchants.length,
        'merchants_by_tier': merchantsByTier,
        'merchants': merchants,
      };
    } catch (e) {
      throw Exception('Failed to fetch merchant statistics: $e');
    }
  }

  /// Check if a tier has available merchants
  static Future<bool> hasMerchantsForTier(String tierId) async {
    try {
      final merchants = await getMerchantsForTier(tierId);
      return merchants.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  /// Get merchants with tier information
  static Future<List<Map<String, dynamic>>> getMerchantsWithTierInfo() async {
    try {
      final response = await _supabase
          .from('merchants')
          .select('''
            *,
            tiers:tier_id (
              id,
              name,
              minimum_investment
            )
          ''')
          .eq('is_active', true)
          .order('display_order', ascending: true);

      return (response as List).cast<Map<String, dynamic>>();
    } catch (e) {
      throw Exception('Failed to fetch merchants with tier info: $e');
    }
  }
}