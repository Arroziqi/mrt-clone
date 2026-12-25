import 'dart:math';

import 'demo_backend.dart';

/// Voucher rules, following the backend's vouchers service.
class DemoVoucher {
  final String code;
  final String description;
  final int? flatDiscount;
  final int? percentage;
  final int? maxDiscount;
  final int minTransaction;
  final int usageLimit;
  final bool expired;
  int usageCount = 0;

  DemoVoucher({
    required this.code,
    required this.description,
    this.flatDiscount,
    this.percentage,
    this.maxDiscount,
    this.minTransaction = 0,
    this.usageLimit = 0,
    this.expired = false,
  });

  /// The discount on [gross], or a [DemoApiError] if the voucher cannot be used.
  int discountFor(int gross) {
    if (expired) throw const DemoApiError(400, 'Voucher has expired');
    if (usageLimit > 0 && usageCount >= usageLimit) {
      throw const DemoApiError(400, 'Voucher usage limit reached');
    }
    if (gross < minTransaction) {
      final thousands = minTransaction ~/ 1000;
      throw DemoApiError(400, 'Minimum transaction amount is Rp $thousands.000');
    }
    var discount = flatDiscount ?? gross * (percentage ?? 0) ~/ 100;
    if (maxDiscount != null) discount = min(discount, maxDiscount!);
    return min(discount, gross);
  }
}

/// The codes the backend seeds.
List<DemoVoucher> buildDemoVouchers() => [
      DemoVoucher(
        code: 'DISKON50',
        description: '50% off, up to Rp 5.000',
        percentage: 50,
        maxDiscount: 5000,
        minTransaction: 3000,
        usageLimit: 100,
      ),
      DemoVoucher(
        code: 'HEMAT3K',
        description: 'Rp 3.000 off orders from Rp 5.000',
        flatDiscount: 3000,
        minTransaction: 5000,
        usageLimit: 50,
      ),
      DemoVoucher(
        code: 'EXPIRED01',
        description: 'Expired voucher, for testing',
        flatDiscount: 1000,
        expired: true,
      ),
    ];
