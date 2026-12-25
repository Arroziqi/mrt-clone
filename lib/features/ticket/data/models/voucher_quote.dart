import 'package:equatable/equatable.dart';

/// Discount preview returned by `POST /vouchers/apply`.
class VoucherQuote extends Equatable {
  final String code;
  final String description;
  final int grossAmount;
  final int discountAmount;
  final int finalAmount;

  const VoucherQuote({
    required this.code,
    required this.description,
    required this.grossAmount,
    required this.discountAmount,
    required this.finalAmount,
  });

  factory VoucherQuote.fromJson(Map<String, dynamic> json) {
    int amount(String key) => (json[key] as num?)?.toInt() ?? 0;
    return VoucherQuote(
      code: json['code'] ?? '',
      description: json['description'] ?? '',
      grossAmount: amount('grossAmount'),
      discountAmount: amount('discountAmount'),
      finalAmount: amount('finalAmount'),
    );
  }

  @override
  List<Object?> get props => [code, description, grossAmount, discountAmount, finalAmount];
}
