import 'package:flutter/material.dart';
import '../../../../../config/theme/app_colors.dart';
import '../../../../../config/theme/app_text_style.dart';
import '../../../../../shared/models/mrt_station.dart';

/// Purchase summary section — shows how the total is made up.
class PurchaseSummary extends StatelessWidget {
  final MrtStation? departure;
  final MrtStation? destination;
  final FareBreakdown fare;
  final int discount;

  const PurchaseSummary({
    super.key,
    required this.departure,
    required this.destination,
    required this.fare,
    this.discount = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Purchase details',
            style: AppTextStyle.body.copyWith(fontWeight: FontWeight.w700, fontSize: 15)),
        const SizedBox(height: 14),
        _Row(
          label: fare.isRoundTrip ? 'Ticket Price (round-trip)' : 'Ticket Price',
          sub: departure != null && destination != null
              ? '(${departure!.name} → ${destination!.name})'
              : null,
          value: formatRp(fare.unitPrice),
        ),
        const SizedBox(height: 8),
        _Row(label: 'Total Tickets', value: '${fare.passengers}'),
        const SizedBox(height: 8),
        _Row(label: 'Ticket Subtotal', value: formatRp(fare.ticketSubtotal)),
        if (fare.hasProtection) ...[
          const SizedBox(height: 8),
          _Row(label: 'Travel protection', value: formatRp(fare.protectionSubtotal)),
        ],
        if (discount > 0) ...[
          const SizedBox(height: 8),
          _Row(label: 'Voucher discount', value: '−${formatRp(discount)}'),
        ],
        const Divider(height: 24),
        _Row(
          label: 'Total Payment',
          value: formatRp(fare.total - discount),
          highlight: true,
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String? sub;
  final String value;
  final bool highlight;

  const _Row({required this.label, required this.value, this.sub, this.highlight = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTextStyle.body.copyWith(
                  fontWeight: highlight ? FontWeight.w700 : FontWeight.w400,
                  color: highlight ? AppColors.signal : AppColors.textPrimary,
                ),
              ),
              if (sub != null) Text(sub!, style: AppTextStyle.bodySmall),
            ],
          ),
        ),
        Text(
          value,
          style: AppTextStyle.body.copyWith(
            fontWeight: highlight ? FontWeight.w700 : FontWeight.w400,
            color: highlight ? AppColors.signal : AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
