import 'package:flutter/material.dart';
import '../../../../../config/app_config.dart';
import '../../../../../config/theme/app_colors.dart';
import '../../../../../config/theme/app_text_style.dart';

/// Info banner shown on the Account page warning that email cannot be changed.
class AccountInfoBanner extends StatelessWidget {
  const AccountInfoBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.inkTint,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.campaign_outlined, color: AppColors.ink, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppConfig.demoMode ? 'Sample profile' : 'Email changes are not permitted',
                  style: AppTextStyle.body.copyWith(
                    color: AppColors.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  AppConfig.demoMode
                      ? 'Editing is off in the demo, so nobody types real personal data here.'
                      : 'The email is connected to the [Google/Apple] account, so it cannot be changed.',
                  style: AppTextStyle.bodySmall.copyWith(color: AppColors.ink),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
