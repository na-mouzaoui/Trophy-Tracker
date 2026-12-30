import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/domain/models.dart';
import '../../../core/domain/progress.dart';
import '../../../core/format.dart';
import '../../../core/widgets/progress_ring.dart';
import '../../library/application/library_providers.dart';

/// Écran Statistiques : palmarès global calculé depuis la bibliothèque locale.
class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final libraryAsync = ref.watch(libraryProvider);
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: libraryAsync.when(
          loading: () => _content(theme, const [], loading: true),
          error: (error, stackTrace) => _content(theme, const []),
          data: (library) => _content(theme, library),
        ),
      ),
    );
  }

  Widget _content(
    ThemeData theme,
    List<LibraryGame> library, {
    bool loading = false,
  }) {
    final hasData = library.isNotEmpty;
    final stats = hasData ? computeLibraryStats(library) : null;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      children: [
        Text(
          'Statistiques',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.6,
          ),
        ),
        const SizedBox(height: 18),
        if (loading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (!hasData)
          const _EmptyStats()
        else ...[
          _SummaryCard(stats: stats!),
          const SizedBox(height: 12),
          _TilesGrid(stats: stats),
          const SizedBox(height: 12),
          _TypeBreakdown(stats: stats),
          const SizedBox(height: 12),
          _PlatformBreakdown(stats: stats),
        ],
      ],
    );
  }
}

class _EmptyStats extends StatelessWidget {
  const _EmptyStats();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 16),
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
              Icons.insights_rounded,
              color: AppColors.textSecondary,
              size: 26,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Aucune statistique',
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

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.stats});

  final LibraryStats stats;

  @override
  Widget build(BuildContext context) {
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
      child: Row(
        children: [
          ProgressRing(percent: stats.percent, size: 92),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: formatIntFr(stats.earned),
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          height: 1.05,
                          letterSpacing: -0.8,
                        ),
                      ),
                      TextSpan(
                        text: ' / ${formatIntFr(stats.total)} trophées',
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
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.gold.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: AppColors.gold.withValues(alpha: 0.28),
                    ),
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
                        '${formatIntFr(stats.points)} pts',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.gold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TilesGrid extends StatelessWidget {
  const _TilesGrid({required this.stats});

  final LibraryStats stats;

  @override
  Widget build(BuildContext context) {
    final ps5 = stats.byPlatform['PS5'] ?? 0;
    final ps4 = stats.byPlatform['PS4'] ?? 0;

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 1.85,
      children: [
        _StatTile(
          label: 'Jeux suivis',
          value: formatIntFr(stats.games),
          hint: '$ps5 PS5 · $ps4 PS4',
        ),
        _StatTile(
          label: 'Trophées obtenus',
          value: formatIntFr(stats.earned),
          hint: '${formatPercentFr(stats.percent)} du total',
        ),
        _StatTile(
          label: 'Jeux terminés',
          value: formatIntFr(stats.completedGames),
          hint: 'à 100 %',
        ),
        _StatTile(
          label: 'Platines',
          value: formatIntFr(stats.platinumGames),
          hint: 'trophées platine',
          gold: true,
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.hint,
    this.gold = false,
  });

  final String label;
  final String value;
  final String hint;
  final bool gold;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.w800,
              height: 1,
              color: gold ? AppColors.gold : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            hint,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _TypeBreakdown extends StatelessWidget {
  const _TypeBreakdown({required this.stats});

  final LibraryStats stats;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'PAR TYPE',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 14),
          for (final type in TrophyType.values)
            Padding(
              padding: EdgeInsets.only(
                bottom: type == TrophyType.bronze ? 0 : 12,
              ),
              child: _TypeRow(
                label: _labelFor(type),
                color: _colorFor(type),
                earned: stats.earnedOf(type),
                total: stats.totalOf(type),
              ),
            ),
        ],
      ),
    );
  }
}

class _TypeRow extends StatelessWidget {
  const _TypeRow({
    required this.label,
    required this.color,
    required this.earned,
    required this.total,
  });

  final String label;
  final Color color;
  final int earned;
  final int total;

  @override
  Widget build(BuildContext context) {
    final ratio = total == 0 ? 0.0 : earned / total;

    return Row(
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        ),
        const SizedBox(width: 9),
        SizedBox(
          width: 52,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 6,
              backgroundColor: AppColors.border,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: 58,
          child: Text(
            '$earned / $total',
            textAlign: TextAlign.right,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

class _PlatformBreakdown extends StatelessWidget {
  const _PlatformBreakdown({required this.stats});

  final LibraryStats stats;

  @override
  Widget build(BuildContext context) {
    final ps5 = stats.byPlatform['PS5'] ?? 0;
    final ps4 = stats.byPlatform['PS4'] ?? 0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'PAR PLATEFORME',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Text(
                'PS5',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primarySoft,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '$ps5 jeu${ps5 > 1 ? 'x' : ''}',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
              const Spacer(),
              Text(
                '$ps4 jeu${ps4 > 1 ? 'x' : ''}',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(width: 6),
              const Text(
                'PS4',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: SizedBox(
              height: 8,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (ps5 > 0)
                    Expanded(
                      flex: ps5,
                      child: const ColoredBox(color: AppColors.primary),
                    ),
                  if (ps5 > 0 && ps4 > 0) const SizedBox(width: 3),
                  if (ps4 > 0)
                    Expanded(
                      flex: ps4,
                      child: const ColoredBox(color: AppColors.accent),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _labelFor(TrophyType type) {
  return switch (type) {
    TrophyType.platinum => 'Platine',
    TrophyType.gold => 'Or',
    TrophyType.silver => 'Argent',
    TrophyType.bronze => 'Bronze',
  };
}

Color _colorFor(TrophyType type) {
  return switch (type) {
    TrophyType.platinum => AppColors.platinum,
    TrophyType.gold => AppColors.gold,
    TrophyType.silver => AppColors.silver,
    TrophyType.bronze => AppColors.bronze,
  };
}
