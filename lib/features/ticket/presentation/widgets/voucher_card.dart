import 'package:flutter/material.dart';
import '../../../../../config/app_config.dart';
import '../../../../../config/theme/app_colors.dart';
import '../../../../../config/theme/app_text_style.dart';
import '../../../../../shared/models/mrt_station.dart';
import '../bloc/voucher/voucher_state.dart';

/// Voucher code input card.
class VoucherCard extends StatelessWidget {
  final TextEditingController controller;

  final VoucherState state;
  final VoidCallback onApply;

  /// The code no longer matches the last answer.
  final VoidCallback onEdited;

  const VoucherCard({
    super.key,
    required this.controller,
    required this.state,
    required this.onApply,
    required this.onEdited,
  });

  static const _sampleCodes = ['DISKON50', 'HEMAT3K', 'EXPIRED01'];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.inkTint,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Voucher Code',
              style: AppTextStyle.body.copyWith(fontWeight: FontWeight.w700, fontSize: 15)),
          const SizedBox(height: 10),
          TextField(
            controller: controller,
            onChanged: (_) => onEdited(),
            onSubmitted: (_) => onApply(),
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(
              hintText: 'E.g., DISKON50',
              hintStyle: AppTextStyle.bodySmall.copyWith(color: AppColors.disabled),
              suffixIcon: TextButton(
                onPressed: state is VoucherChecking ? null : onApply,
                child: const Text('Apply'),
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.border),
              ),
            ),
            style: AppTextStyle.body,
          ),
          const SizedBox(height: 6),
          _message(),
          if (AppConfig.demoMode) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final code in _sampleCodes)
                  ActionChip(
                    label: Text(code),
                    labelStyle: AppTextStyle.bodySmall.copyWith(
                      color: AppColors.ink,
                      fontWeight: FontWeight.w700,
                    ),
                    onPressed: () {
                      controller.text = code;
                      onApply();
                    },
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _message() {
    final (text, color) = switch (state) {
      VoucherNone() => ('Use the voucher code to get a discount', AppColors.ink),
      VoucherChecking() => ('Checking the code…', AppColors.textSecondary),
      VoucherApplied(:final quote) => (
          '${quote.description}. You save ${formatRp(quote.discountAmount)}.',
          AppColors.success,
        ),
      VoucherRejected(:final message) => (message, AppColors.logoutText),
    };
    return Text(text, style: AppTextStyle.bodySmall.copyWith(color: color));
  }
}
