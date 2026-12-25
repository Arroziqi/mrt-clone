import 'package:flutter/material.dart';
import '../config/theme/app_colors.dart';
import '../config/theme/app_text_style.dart';

/// Wraps every demo screen: a permanent notice on top, and a phone-width column
/// on wide windows.
class DemoFrame extends StatelessWidget {
  static const notice = 'Unofficial demo · sample data · no real payments';
  static const _maxWidth = 480.0;

  final Widget child;

  const DemoFrame({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.inkTint,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxWidth),
          child: Column(
            children: [
              Material(
                color: AppColors.accentYellow,
                child: SafeArea(
                  bottom: false,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: Text(
                      notice,
                      textAlign: TextAlign.center,
                      style: AppTextStyle.bodySmall.copyWith(
                        color: AppColors.ink,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: MediaQuery.removePadding(context: context, removeTop: true, child: child),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
