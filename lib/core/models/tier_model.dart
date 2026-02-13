import 'package:equatable/equatable.dart';

class TierModel extends Equatable {
  final String id;
  final String name;
  final int minimumInvestment;
  final int totalSlots;
  final int maxSlotsPerUser;
  final DateTime slotOpenDate;
  final DateTime slotCloseDate;
  final DateTime investmentStartDate;
  final DateTime investmentEndDate;
  final DateTime paymentDate;
  final bool isActive;
  final int availableSlots;
  final DateTime createdAt;

  const TierModel({
    required this.id,
    required this.name,
    required this.minimumInvestment,
    required this.totalSlots,
    required this.maxSlotsPerUser,
    required this.slotOpenDate,
    required this.slotCloseDate,
    required this.investmentStartDate,
    required this.investmentEndDate,
    required this.paymentDate,
    this.isActive = true,
    required this.availableSlots,
    required this.createdAt,
  });

  factory TierModel.fromJson(Map<String, dynamic> json) {
    return TierModel(
      id: json['id'] as String,
      name: json['name'] as String,
      minimumInvestment: json['minimum_investment'] as int,
      totalSlots: json['total_slots'] as int,
      maxSlotsPerUser: json['max_slots_per_user'] as int,
      slotOpenDate: DateTime.parse(json['slot_open_date'] as String),
      slotCloseDate: DateTime.parse(json['slot_close_date'] as String),
      investmentStartDate: DateTime.parse(json['investment_start_date'] as String),
      investmentEndDate: DateTime.parse(json['investment_end_date'] as String),
      paymentDate: DateTime.parse(json['payment_date'] as String),
      isActive: json['is_active'] as bool? ?? true,
      availableSlots: json['available_slots'] as int,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'minimum_investment': minimumInvestment,
      'total_slots': totalSlots,
      'max_slots_per_user': maxSlotsPerUser,
      'slot_open_date': slotOpenDate.toIso8601String(),
      'slot_close_date': slotCloseDate.toIso8601String(),
      'investment_start_date': investmentStartDate.toIso8601String(),
      'investment_end_date': investmentEndDate.toIso8601String(),
      'payment_date': paymentDate.toIso8601String(),
      'is_active': isActive,
      'available_slots': availableSlots,
      'created_at': createdAt.toIso8601String(),
    };
  }

  // Helper methods
  bool get isUpcoming => DateTime.now().isBefore(slotOpenDate);
  bool get isOpen => DateTime.now().isAfter(slotOpenDate) && 
                    DateTime.now().isBefore(slotCloseDate) && 
                    availableSlots > 0;
  bool get isClosed => DateTime.now().isAfter(slotCloseDate) || availableSlots <= 0;
  bool get isInvestmentActive => DateTime.now().isAfter(investmentStartDate) && 
                                DateTime.now().isBefore(investmentEndDate);

  Duration get timeUntilOpen => slotOpenDate.difference(DateTime.now());
  Duration get timeUntilClose => slotCloseDate.difference(DateTime.now());

  @override
  List<Object?> get props => [
        id,
        name,
        minimumInvestment,
        totalSlots,
        maxSlotsPerUser,
        slotOpenDate,
        slotCloseDate,
        investmentStartDate,
        investmentEndDate,
        paymentDate,
        isActive,
        availableSlots,
        createdAt,
      ];
}