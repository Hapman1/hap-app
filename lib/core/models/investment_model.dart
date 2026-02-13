import 'package:equatable/equatable.dart';

enum InvestmentStatus {
  pending,
  active,
  completed,
  cancelled,
}

enum PaymentStatus {
  pending,
  confirmed,
  failed,
}

class InvestmentModel extends Equatable {
  final String id;
  final String userId;
  final String tierId;
  final String merchantId;
  final int numberOfSlots;
  final int totalAmount;
  final String paymentReference;
  final InvestmentStatus status;
  final PaymentStatus paymentStatus;
  final DateTime createdAt;
  final DateTime? confirmedAt;
  final DateTime? completedAt;
  final List<WeeklyPayment> weeklyPayments;

  const InvestmentModel({
    required this.id,
    required this.userId,
    required this.tierId,
    required this.merchantId,
    required this.numberOfSlots,
    required this.totalAmount,
    required this.paymentReference,
    this.status = InvestmentStatus.pending,
    this.paymentStatus = PaymentStatus.pending,
    required this.createdAt,
    this.confirmedAt,
    this.completedAt,
    this.weeklyPayments = const [],
  });

  factory InvestmentModel.fromJson(Map<String, dynamic> json) {
    return InvestmentModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      tierId: json['tier_id'] as String,
      merchantId: json['merchant_id'] as String,
      numberOfSlots: json['number_of_slots'] as int,
      totalAmount: json['total_amount'] as int,
      paymentReference: json['payment_reference'] as String,
      status: InvestmentStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => InvestmentStatus.pending,
      ),
      paymentStatus: PaymentStatus.values.firstWhere(
        (e) => e.name == json['payment_status'],
        orElse: () => PaymentStatus.pending,
      ),
      createdAt: DateTime.parse(json['created_at'] as String),
      confirmedAt: json['confirmed_at'] != null
          ? DateTime.parse(json['confirmed_at'] as String)
          : null,
      completedAt: json['completed_at'] != null
          ? DateTime.parse(json['completed_at'] as String)
          : null,
      weeklyPayments: (json['weekly_payments'] as List<dynamic>?)
              ?.map((e) => WeeklyPayment.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'tier_id': tierId,
      'merchant_id': merchantId,
      'number_of_slots': numberOfSlots,
      'total_amount': totalAmount,
      'payment_reference': paymentReference,
      'status': status.name,
      'payment_status': paymentStatus.name,
      'created_at': createdAt.toIso8601String(),
      'confirmed_at': confirmedAt?.toIso8601String(),
      'completed_at': completedAt?.toIso8601String(),
      'weekly_payments': weeklyPayments.map((e) => e.toJson()).toList(),
    };
  }

  // Calculate total ROI earned
  int get totalRoiEarned {
    return weeklyPayments
        .where((payment) => payment.isPaid)
        .fold(0, (sum, payment) => sum + payment.amount);
  }

  // Calculate expected total ROI (5% weekly for 26 weeks)
  int get expectedTotalRoi {
    return (totalAmount * 0.05 * 26).round();
  }

  // Calculate final payment (50% of capital)
  int get finalPayment {
    return (totalAmount * 0.50).round();
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        tierId,
        merchantId,
        numberOfSlots,
        totalAmount,
        paymentReference,
        status,
        paymentStatus,
        createdAt,
        confirmedAt,
        completedAt,
        weeklyPayments,
      ];
}

class WeeklyPayment extends Equatable {
  final String id;
  final String investmentId;
  final int weekNumber;
  final int amount;
  final DateTime dueDate;
  final DateTime? paidDate;
  final bool isPaid;

  const WeeklyPayment({
    required this.id,
    required this.investmentId,
    required this.weekNumber,
    required this.amount,
    required this.dueDate,
    this.paidDate,
    this.isPaid = false,
  });

  factory WeeklyPayment.fromJson(Map<String, dynamic> json) {
    return WeeklyPayment(
      id: json['id'] as String,
      investmentId: json['investment_id'] as String,
      weekNumber: json['week_number'] as int,
      amount: json['amount'] as int,
      dueDate: DateTime.parse(json['due_date'] as String),
      paidDate: json['paid_date'] != null
          ? DateTime.parse(json['paid_date'] as String)
          : null,
      isPaid: json['is_paid'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'investment_id': investmentId,
      'week_number': weekNumber,
      'amount': amount,
      'due_date': dueDate.toIso8601String(),
      'paid_date': paidDate?.toIso8601String(),
      'is_paid': isPaid,
    };
  }

  @override
  List<Object?> get props => [
        id,
        investmentId,
        weekNumber,
        amount,
        dueDate,
        paidDate,
        isPaid,
      ];
}