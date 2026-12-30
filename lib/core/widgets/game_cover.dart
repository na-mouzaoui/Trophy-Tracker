import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';

/// Jaquette carrée d'un jeu, avec repli si l'image est absente ou indisponible.
class GameCover extends StatelessWidget {
  const GameCover({
    required this.imageUrl,
    required this.size,
    this.radius = 14,
    super.key,
  });

  final String? imageUrl;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final url = imageUrl;

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Container(
        width: size,
        height: size,
        color: AppColors.surfaceHigh,
        alignment: Alignment.center,
        child: url == null || url.isEmpty
            ? Icon(
                Icons.sports_esports_rounded,
                color: AppColors.textSecondary,
                size: size * 0.42,
              )
            : Image.network(
                url,
                width: size,
                height: size,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Icon(
                  Icons.sports_esports_rounded,
                  color: AppColors.textSecondary,
                  size: size * 0.42,
                ),
              ),
      ),
    );
  }
}
