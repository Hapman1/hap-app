import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/tier_model.dart';

class TiersService {
  static final _supabase = Supabase.instance.client;

  /// Fetch all active tiers from the database
  static Future<List<TierModel>> getTiers() async {
    try {
      final response = await _supabase
          .from('tiers')
          .select('*')
          .eq('is_active', true)
          .order('minimum_investment', ascending: true);

      return (response as List)
          .map((tierData) => TierModel.fromJson(tierData))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch tiers: $e');
    }
  }

  /// Fetch a specific tier by ID
  static Future<TierModel?> getTierById(String tierId) async {
    try {
      final response = await _supabase
          .from('tiers')
          .select('*')
          .eq('id', tierId)
          .eq('is_active', true)
          .single();

      return TierModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  /// Update available slots for a tier (used when investments are made)
  static Future<void> updateAvailableSlots(String tierId, int newAvailableSlots) async {
    try {
      await _supabase
          .from('tiers')
          .update({'available_slots': newAvailableSlots})
          .eq('id', tierId);
    } catch (e) {
      throw Exception('Failed to update available slots: $e');
    }
  }

  /// Get tier statistics
  static Future<Map<String, dynamic>> getTierStats() async {
    try {
      final response = await _supabase
          .from('tiers')
          .select('*')
          .eq('is_active', true);

      final tiers = (response as List)
          .map((tierData) => TierModel.fromJson(tierData))
          .toList();

      int totalSlots = 0;
      int availableSlots = 0;
      int openTiers = 0;
      int upcomingTiers = 0;

      for (final tier in tiers) {
        totalSlots += tier.totalSlots;
        availableSlots += tier.availableSlots;
        
        if (tier.isOpen) openTiers++;
        if (tier.isUpcoming) upcomingTiers++;
      }

      return {
        'total_tiers': tiers.length,
        'total_slots': totalSlots,
        'available_slots': availableSlots,
        'occupied_slots': totalSlots - availableSlots,
        'open_tiers': openTiers,
        'upcoming_tiers': upcomingTiers,
        'tiers': tiers,
      };
    } catch (e) {
      throw Exception('Failed to fetch tier statistics: $e');
    }
  }

  /// Check if a tier has available slots
  static Future<bool> hasSlotsAvailable(String tierId, int requestedSlots) async {
    try {
      final tier = await getTierById(tierId);
      return tier != null && tier.availableSlots >= requestedSlots;
    } catch (e) {
      return false;
    }
  }

  /// Get tiers that are currently open for investment
  static Future<List<TierModel>> getOpenTiers() async {
    try {
      final allTiers = await getTiers();
      return allTiers.where((tier) => tier.isOpen).toList();
    } catch (e) {
      throw Exception('Failed to fetch open tiers: $e');
    }
  }

  /// Get upcoming tiers
  static Future<List<TierModel>> getUpcomingTiers() async {
    try {
      final allTiers = await getTiers();
      return allTiers.where((tier) => tier.isUpcoming).toList();
    } catch (e) {
      throw Exception('Failed to fetch upcoming tiers: $e');
    }
  }
}