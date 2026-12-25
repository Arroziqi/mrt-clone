import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../config/theme/app_colors.dart';
import '../../../../config/theme/app_text_style.dart';
import 'menu_grid_item.dart';

class _MenuEntry {
  final IconData icon;
  final String label;
  final bool isNew;
  final Color bgColor;
  const _MenuEntry(this.icon, this.label, {this.isNew = false, this.bgColor = AppColors.inkTint});
}

const List<_MenuEntry> _kMenuItems = [
  _MenuEntry(Icons.directions_bike, 'Bike Share', isNew: true, bgColor: Color(0xFFFFECE0)),
  _MenuEntry(Icons.motorcycle, 'Feeder', isNew: true, bgColor: AppColors.inkTint),
  _MenuEntry(Icons.confirmation_number_outlined, 'Ticket', bgColor: AppColors.inkTint),
  _MenuEntry(Icons.schedule, 'Schedule', bgColor: AppColors.inkTint),
  _MenuEntry(Icons.train, 'Station', bgColor: AppColors.inkTint),
  _MenuEntry(Icons.store, 'Tenant', bgColor: AppColors.inkTint),
  _MenuEntry(Icons.stars, 'Points', bgColor: Color(0xFFFFF9C4)),
  _MenuEntry(Icons.more_horiz, 'Other', bgColor: Color(0xFFF5F5F5)),
];

const Map<int, String> _kRoutes = {
  2: '/buy-ticket',  // Ticket
  3: '/schedule',   // Schedule
  4: '/schedule',   // Station
};

/// The menu grid showing 8 icons in two rows.
class MainMenuGrid extends StatelessWidget {
  const MainMenuGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Menu',
            style: AppTextStyle.body.copyWith(fontWeight: FontWeight.w700, fontSize: 15),
          ),
          const SizedBox(height: 4),
          Text(
            'Enjoy our various features for your mobility & your lifestyle!',
            style: AppTextStyle.bodySmall,
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: 16,
              crossAxisSpacing: 8,
              childAspectRatio: 0.72,
            ),
            itemCount: _kMenuItems.length,
            itemBuilder: (_, i) {
              final e = _kMenuItems[i];
              return GestureDetector(
                onTap: () {
                  final route = _kRoutes[i];
                  if (route != null) {
                    context.push(route);
                  } else {
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(const SnackBar(content: Text('This menu is only a placeholder.')));
                  }
                },
                child: MenuGridItem(
                  icon: e.icon,
                  label: e.label,
                  iconBgColor: e.bgColor,
                  isNew: e.isNew,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
