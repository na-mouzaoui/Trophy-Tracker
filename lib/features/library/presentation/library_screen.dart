import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/domain/models.dart';
import '../../../core/domain/progress.dart';
import '../../../core/format.dart';
import '../../../core/widgets/game_cover.dart';
import '../../../core/widgets/platform_pill.dart';
import '../application/library_providers.dart';

/// Écran Bibliothèque : tableau de bord global + jeux suivis.
class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final libraryAsync = ref.watch(libraryProvider);
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: libraryAsync.when(
          loading: () =>
              _LibraryContent(theme: theme, library: const [], loading: true),
          error: (error, stackTrace) =>
              _LibraryContent(theme: theme, library: const []),
          data: (library) => _LibraryContent(theme: theme, library: library),
        ),
      ),
    );
  }
}

class _LibraryContent extends StatelessWidget {
  const _LibraryContent({
    required this.theme,
    required this.library,
    this.loading = false,
  });

  final ThemeData theme;
  final List<LibraryGame> library;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final hasGames = library.isNotEmpty;
    final stats = hasGames ? computeLibraryStats(library) : null;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      children: [
        Text(
          'Ma bibliothèque',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.6,
          ),
        ),
        const SizedBox(height: 18),
        _OverviewCard(stats: stats),
        const SizedBox(height: 24),
        Row(
          children: [
            Text(
              'Jeux',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const Spacer(),
            if (hasGames)
              Text(
                '${library.length} jeu${library.length > 1 ? 'x' : ''}',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (loading && !hasGames)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 32),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (!hasGames)
          const _EmptyGames()
        else
          for (final entry in library) ...[
            _GameCard(entry: entry),
            const SizedBox(height: 12),
          ],
      ],
    );
  }
}

class _OverviewCard extends StatelessWidget {
  const _OverviewCard({required this.stats});

  final LibraryStats? stats;

  @override
  Widget build(BuildContext context) {
    final stats = this.stats;
    final earned = stats?.earned;
    final totals = stats?.total;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.border),
        gradient: const LinearGradient(
          colors: [Color(0xFF1A2036), AppColors.surface],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              _ProgressRing(percent: stats?.percent, size: 92),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: earned == null ? '—' : formatIntFr(earned),
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              height: 1.05,
                              letterSpacing: -0.8,
                            ),
                          ),
                          TextSpan(
                            text:
                                ' / ${totals == null ? '—' : formatIntFr(totals)} trophées',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    _PointsPill(points: stats?.points),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _TypeTile(
                  label: 'Platine',
                  color: AppColors.platinum,
                  earned: stats?.earnedOf(TrophyType.platinum),
                  total: stats?.totalOf(TrophyType.platinum),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _TypeTile(
                  label: 'Or',
                  color: AppColors.gold,
                  earned: stats?.earnedOf(TrophyType.gold),
                  total: stats?.totalOf(TrophyType.gold),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _TypeTile(
                  label: 'Argent',
                  color: AppColors.silver,
                  earned: stats?.earnedOf(TrophyType.silver),
                  total: stats?.totalOf(TrophyType.silver),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _TypeTile(
                  label: 'Bronze',
                  color: AppColors.bronze,
                  earned: stats?.earnedOf(TrophyType.bronze),
                  total: stats?.totalOf(TrophyType.bronze),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PointsPill extends StatelessWidget {
  const _PointsPill({this.points});

  final int? points;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.gold.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.28)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.emoji_events_rounded,
            size: 14,
            color: AppColors.gold,
          ),
          const SizedBox(width: 5),
          Text(
            '${points == null ? '—' : formatIntFr(points!)} pts',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.gold,
            ),
          ),
        ],
      ),
    );
  }
}

class _TypeTile extends StatelessWidget {
  const _TypeTile({
    required this.label,
    required this.color,
    this.earned,
    this.total,
  });

  final String label;
  final Color color;
  final int? earned;
  final int? total;

  @override
  Widget build(BuildContext context) {
    final value =
        '${earned == null ? '—' : formatIntFr(earned!)} / ${total == null ? '—' : formatIntFr(total!)}';

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
      decoration: BoxDecoration(
        color: AppColors.background.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.7)),
      ),
      child: Column(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withValues(alpha: 0.16),
            ),
            child: Icon(Icons.emoji_events_rounded, size: 14, color: color),
          ),
          const SizedBox(height: 7),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              fontSize: 8.5,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressRing extends StatelessWidget {
  const _ProgressRing({required this.percent, required this.size});

  final double? percent;
  final double size;

  @override
  Widget build(BuildContext context) {
    final value = percent;
    final label = value == null ? '—' : formatPercentFr(value);

    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RingPainter(percent: value),
        child: Center(
          child: Text(
            label,
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.percent});

  final double? percent;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 9.0;
    final center = size.center(Offset.zero);
    final radius = (size.shortestSide - stroke) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = AppColors.border;
    canvas.drawCircle(center, radius, track);

    final value = percent;
    if (value == null) return;
    final clamped = (value / 100).clamp(0.0, 1.0).toDouble();
    if (clamped == 0) return;

    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..shader = const SweepGradient(
        colors: [AppColors.primary, AppColors.accent],
        transform: GradientRotation(-math.pi / 2),
      ).createShader(rect);
    canvas.drawArc(rect, -math.pi / 2, 2 * math.pi * clamped, false, arc);
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.percent != percent;
}

class _EmptyGames extends StatelessWidget {
  const _EmptyGames();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.background.withValues(alpha: 0.5),
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.border),
            ),
            child: const Icon(
              Icons.emoji_events_outlined,
              color: AppColors.textSecondary,
              size: 26,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Aucun jeu',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _GameCard extends StatelessWidget {
  const _GameCard({required this.entry});

  final LibraryGame entry;

  @override
  Widget build(BuildContext context) {
    final progress = computeProgress(entry);
    final ratio = (progress.percent / 100).clamp(0.0, 1.0).toDouble();

    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(
          '/game?slug=${Uri.encodeQueryComponent(entry.game.slug)}',
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              GameCover(imageUrl: entry.game.image, size: 58, radius: 16),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            entry.game.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.textMuted,
                          size: 20,
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    PlatformPill(platform: entry.game.platform),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: ratio,
                        minHeight: 6,
                        backgroundColor: AppColors.border,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 7),
                    Row(
                      children: [
                        Text(
                          '${progress.earned} / ${progress.total} trophées',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          formatPercentFr(progress.percent),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
