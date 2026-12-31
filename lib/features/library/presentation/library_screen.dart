import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/domain/models.dart';
import '../../../core/domain/progress.dart';
import '../../../core/format.dart';
import '../../../core/widgets/game_cover.dart';
import '../../../core/widgets/platform_pill.dart';
import '../../../core/widgets/progress_ring.dart';
import '../application/library_providers.dart';

enum _LibraryFilter { all, active, completed, platinum }

enum _LibrarySort { recent, progress, title }

/// Écran Bibliothèque : tableau de bord global, filtres, tri et jeux suivis.
class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  _LibraryFilter _filter = _LibraryFilter.all;
  _LibrarySort _sort = _LibrarySort.recent;

  @override
  Widget build(BuildContext context) {
    final libraryAsync = ref.watch(libraryProvider);
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: libraryAsync.when(
          loading: () => _buildContent(theme, const [], loading: true),
          error: (error, stackTrace) => _buildContent(theme, const []),
          data: (library) => _buildContent(theme, library),
        ),
      ),
    );
  }

  Widget _buildContent(
    ThemeData theme,
    List<LibraryGame> library, {
    bool loading = false,
  }) {
    final hasGames = library.isNotEmpty;
    final stats = hasGames ? computeLibraryStats(library) : null;

    final rows = [
      for (final entry in library)
        (entry: entry, progress: computeProgress(entry)),
    ];
    final counts = <_LibraryFilter, int>{
      _LibraryFilter.all: rows.length,
      _LibraryFilter.active: rows.where((row) => !row.progress.complete).length,
      _LibraryFilter.completed: rows
          .where((row) => row.progress.complete)
          .length,
      _LibraryFilter.platinum: rows
          .where((row) => row.progress.platinumEarned)
          .length,
    };

    final visible =
        rows.where((row) {
          return switch (_filter) {
            _LibraryFilter.all => true,
            _LibraryFilter.active => !row.progress.complete,
            _LibraryFilter.completed => row.progress.complete,
            _LibraryFilter.platinum => row.progress.platinumEarned,
          };
        }).toList()..sort((a, b) {
          return switch (_sort) {
            _LibrarySort.recent => b.entry.addedAt.compareTo(a.entry.addedAt),
            _LibrarySort.progress => b.progress.percent.compareTo(
              a.progress.percent,
            ),
            _LibrarySort.title => a.entry.game.title.toLowerCase().compareTo(
              b.entry.game.title.toLowerCase(),
            ),
          };
        });

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Ma bibliothèque',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.6,
                ),
              ),
            ),
            IconButton(
              tooltip: 'Paramètres',
              onPressed: () => context.push('/settings'),
              icon: const Icon(
                Icons.settings_outlined,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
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
        if (hasGames) ...[
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _LibraryChip(
                        label: 'Tous',
                        count: counts[_LibraryFilter.all]!,
                        selected: _filter == _LibraryFilter.all,
                        onTap: () =>
                            setState(() => _filter = _LibraryFilter.all),
                      ),
                      const SizedBox(width: 8),
                      _LibraryChip(
                        label: 'À compléter',
                        count: counts[_LibraryFilter.active]!,
                        selected: _filter == _LibraryFilter.active,
                        onTap: () =>
                            setState(() => _filter = _LibraryFilter.active),
                      ),
                      const SizedBox(width: 8),
                      _LibraryChip(
                        label: 'Terminés',
                        count: counts[_LibraryFilter.completed]!,
                        selected: _filter == _LibraryFilter.completed,
                        onTap: () =>
                            setState(() => _filter = _LibraryFilter.completed),
                      ),
                      const SizedBox(width: 8),
                      _LibraryChip(
                        label: 'Platines',
                        count: counts[_LibraryFilter.platinum]!,
                        selected: _filter == _LibraryFilter.platinum,
                        onTap: () =>
                            setState(() => _filter = _LibraryFilter.platinum),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _SortButton(
                sort: _sort,
                onChanged: (sort) => setState(() => _sort = sort),
              ),
            ],
          ),
        ],
        const SizedBox(height: 12),
        if (loading && !hasGames)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 32),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (!hasGames)
          const _EmptyGames()
        else if (visible.isEmpty)
          _EmptyFilterView(
            onShowAll: () => setState(() => _filter = _LibraryFilter.all),
          )
        else
          for (final row in visible) ...[
            _GameCard(entry: row.entry),
            const SizedBox(height: 12),
          ],
      ],
    );
  }
}

class _LibraryChip extends StatelessWidget {
  const _LibraryChip({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primary : AppColors.surface,
      shape: StadiumBorder(
        side: BorderSide(
          color: selected ? AppColors.primary : AppColors.border,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : AppColors.textSecondary,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '$count',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: selected
                      ? Colors.white.withValues(alpha: 0.85)
                      : AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SortButton extends StatelessWidget {
  const _SortButton({required this.sort, required this.onChanged});

  final _LibrarySort sort;
  final ValueChanged<_LibrarySort> onChanged;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<_LibrarySort>(
      tooltip: 'Trier',
      color: AppColors.surfaceHigh,
      initialValue: sort,
      onSelected: onChanged,
      itemBuilder: (context) => [
        for (final option in _LibrarySort.values)
          PopupMenuItem(
            value: option,
            child: Row(
              children: [
                SizedBox(
                  width: 20,
                  child: option == sort
                      ? const Icon(
                          Icons.check_rounded,
                          size: 16,
                          color: AppColors.primarySoft,
                        )
                      : null,
                ),
                Text(_sortLabel(option)),
              ],
            ),
          ),
      ],
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.surface,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.border),
        ),
        child: const Icon(
          Icons.swap_vert_rounded,
          size: 18,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}

String _sortLabel(_LibrarySort sort) {
  return switch (sort) {
    _LibrarySort.recent => 'Plus récents',
    _LibrarySort.progress => 'Progression',
    _LibrarySort.title => 'Titre (A → Z)',
  };
}

class _EmptyFilterView extends StatelessWidget {
  const _EmptyFilterView({required this.onShowAll});

  final VoidCallback onShowAll;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          const Text(
            'Aucun jeu dans cette vue',
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          TextButton(
            onPressed: onShowAll,
            child: const Text('Voir tous les jeux'),
          ),
        ],
      ),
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
              ProgressRing(percent: stats?.percent, size: 92),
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
