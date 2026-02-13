import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/investment_model.dart';
import '../services/supabase_service.dart';

// Provider to track pending investments
final pendingInvestmentsProvider = FutureProvider<List<InvestmentModel>>((ref) async {
  final user = SupabaseService.currentUser;
  if (user == null) return [];

  try {
    final response = await SupabaseService.from('investments')
        .select('*')
        .eq('user_id', user.id)
        .eq('status', 'pending')
        .order('created_at', ascending: false);

    return (response as List)
        .map((json) => InvestmentModel.fromJson(json))
        .toList();
  } catch (e) {
    return [];
  }
});

// Provider to track all user investments
final userInvestmentsProvider = FutureProvider<List<InvestmentModel>>((ref) async {
  final user = SupabaseService.currentUser;
  if (user == null) return [];

  try {
    // Fetch investments with their weekly payments
    final response = await SupabaseService.from('investments')
        .select('''
          *,
          weekly_payments (
            id,
            investment_id,
            week_number,
            amount,
            due_date,
            paid_date,
            is_paid
          )
        ''')
        .eq('user_id', user.id)
        .order('created_at', ascending: false);

    return (response as List)
        .map((json) => InvestmentModel.fromJson(json))
        .toList();
  } catch (e) {
    // Fallback to basic investment data if weekly_payments table doesn't exist yet
    try {
      final response = await SupabaseService.from('investments')
          .select('*')
          .eq('user_id', user.id)
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => InvestmentModel.fromJson(json))
          .toList();
    } catch (e) {
      return [];
    }
  }
});

// Provider to check if user has any pending investments
final hasPendingInvestmentsProvider = Provider<bool>((ref) {
  final pendingInvestments = ref.watch(pendingInvestmentsProvider);
  return pendingInvestments.when(
    data: (investments) => investments.isNotEmpty,
    loading: () => false,
    error: (_, __) => false,
  );
});