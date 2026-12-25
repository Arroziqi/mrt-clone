import 'package:flutter/material.dart';
import '../../config/app_config.dart';
import '../../config/theme/app_colors.dart';
import '../../config/theme/app_text_style.dart';

/// The app's own mark: a yellow line bullet with two tracks, and its name.
class BrandMark extends StatelessWidget {
  final double size;
  final Color color;

  const BrandMark({super.key, this.size = 40, this.color = AppColors.ink});

  @override
  Widget build(BuildContext context) {
    Widget track() => Container(
          width: size * 0.12,
          height: size * 0.5,
          margin: EdgeInsets.symmetric(horizontal: size * 0.07),
          color: AppColors.ink,
        );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: const BoxDecoration(color: AppColors.accentYellow, shape: BoxShape.circle),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [track(), track()]),
        ),
        SizedBox(width: size * 0.25),
        Text(
          AppConfig.appName,
          style: AppTextStyle.headline.copyWith(
            color: color,
            fontSize: size * 0.8,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}
