import 'package:flutter/material.dart';
import '../config/theme/app_colors.dart';
import '../config/theme/app_text_style.dart';
import '../shared/models/mrt_station.dart';
import '../shared/widget/app_button.dart';
import 'demo_backend.dart';

/// Stands in for the hosted payment page. It asks for nothing: the buttons only
/// send the demo backend the notification a payment gateway would send, and the
/// checkout page finds out by polling, as it does in the real app.
class DemoInvoiceView extends StatefulWidget {
  final DemoBackend backend;
  final String orderId;

  const DemoInvoiceView({super.key, required this.backend, required this.orderId});

  @override
  State<DemoInvoiceView> createState() => _DemoInvoiceViewState();
}

class _DemoInvoiceViewState extends State<DemoInvoiceView> {
  late final Map<String, dynamic> _invoice = widget.backend.invoice(widget.orderId);
  bool _settled = false;

  void _settle({required bool paid}) {
    widget.backend.settleInvoice(widget.orderId, paid: paid);
    setState(() => _settled = true);
  }

  @override
  Widget build(BuildContext context) {
    final voucher = _invoice['voucherCode'] as String?;
    return ColoredBox(
      color: AppColors.background,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.accentYellow.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'Simulated payment. No money moves and no card, PIN or account is needed.',
              style: AppTextStyle.body.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Sample invoice', style: AppTextStyle.title.copyWith(fontWeight: FontWeight.w800)),
                Text(widget.orderId, style: AppTextStyle.bodySmall),
                const Divider(height: 32),
                _Line('Order total', formatRp(_invoice['grossAmount'] as int)),
                if (voucher != null)
                  _Line('Voucher $voucher', '−${formatRp(_invoice['discountAmount'] as int)}'),
                _Line('Amount due', formatRp(_invoice['finalAmount'] as int), strong: true),
              ],
            ),
          ),
          const SizedBox(height: 20),
          if (_settled)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.ink),
                ),
                const SizedBox(width: 12),
                Flexible(
                  child: Text('Waiting for the app to pick up the result…', style: AppTextStyle.body),
                ),
              ],
            )
          else ...[
            AppButton(
              text: 'Simulate successful payment',
              variant: AppButtonVariant.action,
              onPressed: () => _settle(paid: true),
            ),
            const SizedBox(height: 12),
            AppButton(
              text: 'Let the invoice expire',
              variant: AppButtonVariant.softPrimary,
              onPressed: () => _settle(paid: false),
            ),
          ],
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  final String label;
  final String value;
  final bool strong;

  const _Line(this.label, this.value, {this.strong = false});

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyle.body.copyWith(fontWeight: strong ? FontWeight.w800 : null);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(value, style: style),
        ],
      ),
    );
  }
}
