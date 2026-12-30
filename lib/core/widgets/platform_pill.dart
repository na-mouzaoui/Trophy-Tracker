import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';

class PlatformPill extends StatelessWidget {
  const PlatformPill({required this.platform, super.key});

  final String platform;

  @override
  Widget build(BuildContext context) {
    final color = platform == 'PS5' ? AppColors.primarySoft : AppColors.accent;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        platform,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: color,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}
