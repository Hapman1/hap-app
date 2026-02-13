import 'package:equatable/equatable.dart';

class MerchantModel extends Equatable {
  final String id;
  final String name;
  final String whatsappNumber;
  final String email;
  final String bankName;
  final String accountNumber;
  final String accountName;
  final String? tierId;
  final bool isActive;
  final int displayOrder;
  final DateTime createdAt;

  const MerchantModel({
    required this.id,
    required this.name,
    required this.whatsappNumber,
    required this.email,
    required this.bankName,
    required this.accountNumber,
    required this.accountName,
    this.tierId,
    this.isActive = true,
    this.displayOrder = 1,
    required this.createdAt,
  });

  factory MerchantModel.fromJson(Map<String, dynamic> json) {
    return MerchantModel(
      id: json['id'] as String,
      name: json['name'] as String,
      whatsappNumber: json['whatsapp_number'] as String,
      email: json['email'] as String,
      bankName: json['bank_name'] as String,
      accountNumber: json['account_number'] as String,
      accountName: json['account_name'] as String,
      tierId: json['tier_id'] as String?,
      isActive: json['is_active'] as bool? ?? true,
      displayOrder: json['display_order'] as int? ?? 1,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'whatsapp_number': whatsappNumber,
      'email': email,
      'bank_name': bankName,
      'account_number': accountNumber,
      'account_name': accountName,
      'tier_id': tierId,
      'is_active': isActive,
      'display_order': displayOrder,
      'created_at': createdAt.toIso8601String(),
    };
  }

  // Helper methods
  String get formattedWhatsApp => whatsappNumber.startsWith('+') 
      ? whatsappNumber 
      : '+234${whatsappNumber.substring(1)}';

  String get whatsappUrl => 'https://wa.me/${formattedWhatsApp.replaceAll('+', '')}';

  @override
  List<Object?> get props => [
        id,
        name,
        whatsappNumber,
        email,
        bankName,
        accountNumber,
        accountName,
        tierId,
        isActive,
        displayOrder,
        createdAt,
      ];
}