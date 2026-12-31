import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/domain/guide.dart';
import '../../../core/domain/models.dart';
import '../../../core/domain/progress.dart';
import '../../../core/format.dart';
import '../../../core/network/psntl_client.dart';
import '../../../core/widgets/game_cover.dart';
import '../../../core/widgets/platform_pill.dart';
import '../../guides/application/guide_service.dart';
import '../../guides/application/translation_service.dart';
import '../../library/application/library_providers.dart';

enum _TrophyFilter { all, earned, missing }

/// Page des trophées d'un jeu : consultation libre depuis PSNTL, ajout
/// explicite à la bibliothèque, progression et cochage des trophées.
class GameTrophiesScreen extends ConsumerStatefulWidget {
  const GameTrophiesScreen({required this.slug, super.key});

  final String slug;

  @override
  ConsumerState<GameTrophiesScreen> createState() => _GameTrophiesScreenState();
}

class _GameTrophiesScreenState extends ConsumerState<GameTrophiesScreen> {
  _TrophyFilter _filter = _TrophyFilter.all;
  final Set<String> _revealed = {};
  final Set<String> _expanded = {};
  final Map<String, bool> _groupExpanded = {};
  GameDetail? _preview;
  bool _adding = false;
  String? _loadError;

  void _toggleExpanded(String trophyId) {
    setState(() {
      if (!_expanded.remove(trophyId)) _expanded.add(trophyId);
    });
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loadError = null;
      _preview = null;
    });
    try {
      final repository = ref.read(libraryRepositoryProvider);
      if (await repository.hasGame(widget.slug)) return;
      final detail = await ref.read(psntlClientProvider).fetchGame(widget.slug);
      if (!mounted) return;
      setState(() => _preview = detail);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadError = error is PsntlException
            ? error.message
            : 'Impossible de charger ce jeu. Vérifie ta connexion et réessaie.';
      });
    }
  }

  Future<void> _addToLibrary() async {
    final detail = _preview;
    if (detail == null || _adding) return;
    setState(() => _adding = true);
    try {
      await ref.read(libraryRepositoryProvider).importGame(detail);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossible d’ajouter ce jeu.')),
      );
    } finally {
      if (mounted) setState(() => _adding = false);
    }
  }

  void _goBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  void _toggle(Trophy trophy) {
    unawaited(
      ref.read(libraryRepositoryProvider).toggleTrophy(widget.slug, trophy.id),
    );
  }

  void _toggleGroup(TrophyGroup group, bool earned) {
    unawaited(
      ref
          .read(libraryRepositoryProvider)
          .setGroupEarned(widget.slug, group.id, earned),
    );
  }

  Future<void> _confirmRemove() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Retirer ce jeu ?'),
        content: const Text(
          'La progression enregistrée pour ce jeu sera supprimée.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Retirer'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    await ref.read(libraryRepositoryProvider).removeGame(widget.slug);
    if (!mounted) return;
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.slug.isEmpty) {
      return _ScaffoldFrame(
        onBack: _goBack,
        child: const _ErrorView(message: 'Jeu introuvable.'),
      );
    }

    final gameAsync = ref.watch(gameProvider(widget.slug));
    return gameAsync.when(
      loading: () => _ScaffoldFrame(
        onBack: _goBack,
        child: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, stackTrace) => _ScaffoldFrame(
        onBack: _goBack,
        child: _ErrorView(
          message: 'Impossible de charger ce jeu.',
          onRetry: _load,
        ),
      ),
      data: (entry) {
        if (entry == null) {
          if (_loadError != null) {
            return _ScaffoldFrame(
              onBack: _goBack,
              child: _ErrorView(message: _loadError!, onRetry: _load),
            );
          }
          final preview = _preview;
          if (preview != null) {
            return _buildPage(
              LibraryGame(
                game: preview,
                earned: const {},
                addedAt: DateTime.now(),
              ),
              inLibrary: false,
            );
          }
          return _ScaffoldFrame(
            onBack: _goBack,
            child: const Center(child: CircularProgressIndicator()),
          );
        }
        return _buildPage(entry, inLibrary: true);
      },
    );
  }

  Widget _buildPage(LibraryGame entry, {required bool inLibrary}) {
    final game = entry.game;
    final progress = computeProgress(entry);

    final visibleGroups = <_VisibleGroup>[];
    for (final group in game.groups) {
      final trophies = group.trophies.where((trophy) {
        final earned = entry.earned.containsKey(trophy.id);
        return switch (_filter) {
          _TrophyFilter.all => true,
          _TrophyFilter.earned => earned,
          _TrophyFilter.missing => !earned,
        };
      }).toList();
      if (trophies.isNotEmpty) {
        visibleGroups.add(_VisibleGroup(group: group, trophies: trophies));
      }
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _TopBar(
              title: game.title,
              onBack: _goBack,
              trailing: inLibrary
                  ? IconButton(
                      onPressed: _confirmRemove,
                      tooltip: 'Retirer ce jeu',
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: AppColors.textSecondary,
                      ),
                    )
                  : null,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 28),
                children: [
                  _Hero(game: game),
                  const SizedBox(height: 16),
                  _ProgressCard(progress: progress),
                  if (!inLibrary) ...[
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _adding ? null : _addToLibrary,
                        icon: _adding
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.add_rounded, size: 19),
                        label: Text(
                          _adding
                              ? 'Ajout à la bibliothèque…'
                              : 'Ajouter à la bibliothèque',
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  _FilterChips(
                    filter: _filter,
                    progress: progress,
                    onChanged: (filter) => setState(() => _filter = filter),
                  ),
                  const SizedBox(height: 4),
                  if (visibleGroups.isEmpty)
                    _EmptyFilter(
                      filter: _filter,
                      onShowAll: () =>
                          setState(() => _filter = _TrophyFilter.all),
                    )
                  else
                    for (final visible in visibleGroups)
                      _GroupSection(
                        group: visible.group,
                        trophies: visible.trophies,
                        entry: entry,
                        revealed: _revealed,
                        expandedIds: _expanded,
                        editable: inLibrary,
                        isExpanded:
                            _groupExpanded[visible.group.id] ??
                            !visible.group.isDlc,
                        onToggleCollapse: () => setState(() {
                          final current =
                              _groupExpanded[visible.group.id] ??
                              !visible.group.isDlc;
                          _groupExpanded[visible.group.id] = !current;
                        }),
                        onToggle: _toggle,
                        onToggleGroup: _toggleGroup,
                        onReveal: (id) => setState(() => _revealed.add(id)),
                        onToggleExpand: _toggleExpanded,
                      ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VisibleGroup {
  const _VisibleGroup({required this.group, required this.trophies});

  final TrophyGroup group;
  final List<Trophy> trophies;
}

class _ScaffoldFrame extends StatelessWidget {
  const _ScaffoldFrame({required this.onBack, required this.child});

  final VoidCallback onBack;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _TopBar(title: 'Trophées', onBack: onBack),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.title, required this.onBack, this.trailing});

  final String title;
  final VoidCallback onBack;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(6, 6, 10, 8),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: onBack,
            tooltip: 'Retour',
            icon: const Icon(
              Icons.arrow_back_rounded,
              color: AppColors.textPrimary,
            ),
          ),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              size: 40,
              color: AppColors.textMuted,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13.5,
                color: AppColors.textSecondary,
              ),
            ),
            if (onRetry != null)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: OutlinedButton(
                  onPressed: onRetry,
                  child: const Text('Réessayer'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.game});

  final GameDetail game;

  @override
  Widget build(BuildContext context) {
    final dlcCount = game.groups.where((group) => group.isDlc).length;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GameCover(imageUrl: game.image, size: 68, radius: 18),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                game.title,
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  height: 1.2,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 7),
              Row(
                children: [
                  PlatformPill(platform: game.platform),
                  const SizedBox(width: 8),
                  Text(
                    '${game.totalTrophies} trophées'
                    '${dlcCount > 0 ? ' · $dlcCount DLC' : ''}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.progress});

  final TrophyProgress progress;

  @override
  Widget build(BuildContext context) {
    final ratio = (progress.percent / 100).clamp(0.0, 1.0).toDouble();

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
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatPercentFr(progress.percent),
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  height: 1,
                  letterSpacing: -0.6,
                ),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Text(
                  '${progress.earned} / ${progress.total} trophées',
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 8,
              backgroundColor: AppColors.border,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.primary,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (final type in TrophyType.values) ...[
                if (type != TrophyType.values.first) const SizedBox(width: 6),
                Expanded(
                  child: _MiniCounter(
                    label: _labelFor(type),
                    earned: progress.earnedOf(type),
                    total: progress.totalOf(type),
                  ),
                ),
              ],
            ],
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

class _MiniCounter extends StatelessWidget {
  const _MiniCounter({
    required this.label,
    required this.earned,
    required this.total,
  });

  final String label;
  final int earned;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      decoration: BoxDecoration(
        color: AppColors.background.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.7)),
      ),
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '$earned / $total',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              fontSize: 8.5,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChips extends StatelessWidget {
  const _FilterChips({
    required this.filter,
    required this.progress,
    required this.onChanged,
  });

  final _TrophyFilter filter;
  final TrophyProgress progress;
  final ValueChanged<_TrophyFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    final chips = [
      (filter: _TrophyFilter.all, label: 'Tous', count: progress.total),
      (filter: _TrophyFilter.earned, label: 'Obtenus', count: progress.earned),
      (
        filter: _TrophyFilter.missing,
        label: 'Manquants',
        count: progress.missing,
      ),
    ];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final chip in chips)
          _FilterChip(
            label: chip.label,
            count: chip.count,
            selected: filter == chip.filter,
            onTap: () => onChanged(chip.filter),
          ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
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
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : AppColors.textSecondary,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '$count',
                style: TextStyle(
                  fontSize: 12,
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

class _EmptyFilter extends StatelessWidget {
  const _EmptyFilter({required this.filter, required this.onShowAll});

  final _TrophyFilter filter;
  final VoidCallback onShowAll;

  @override
  Widget build(BuildContext context) {
    final message = switch (filter) {
      _TrophyFilter.earned => 'Aucun trophée coché',
      _TrophyFilter.missing => 'Tous les trophées sont cochés',
      _TrophyFilter.all => 'Aucun trophée',
    };

    return Padding(
      padding: const EdgeInsets.only(top: 36),
      child: Column(
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          if (filter != _TrophyFilter.all)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: OutlinedButton(
                onPressed: onShowAll,
                child: const Text('Voir tous les trophées'),
              ),
            ),
        ],
      ),
    );
  }
}

class _GroupSection extends StatelessWidget {
  const _GroupSection({
    required this.group,
    required this.trophies,
    required this.entry,
    required this.revealed,
    required this.expandedIds,
    required this.editable,
    required this.isExpanded,
    required this.onToggleCollapse,
    required this.onToggle,
    required this.onToggleGroup,
    required this.onReveal,
    required this.onToggleExpand,
  });

  final TrophyGroup group;
  final List<Trophy> trophies;
  final LibraryGame entry;
  final Set<String> revealed;
  final Set<String> expandedIds;
  final bool editable;
  final bool isExpanded;
  final VoidCallback onToggleCollapse;
  final ValueChanged<Trophy> onToggle;
  final void Function(TrophyGroup group, bool earned) onToggleGroup;
  final ValueChanged<String> onReveal;
  final ValueChanged<String> onToggleExpand;

  @override
  Widget build(BuildContext context) {
    final earnedInGroup = group.trophies
        .where((trophy) => entry.earned.containsKey(trophy.id))
        .length;
    final allEarned =
        group.trophies.isNotEmpty && earnedInGroup == group.trophies.length;

    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: onToggleCollapse,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        group.name,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    if (group.isDlc) ...[
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 7,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.primary.withValues(
                                            alpha: 0.16,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            999,
                                          ),
                                        ),
                                        child: const Text(
                                          'DLC',
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.primarySoft,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '$earnedInGroup / ${group.trophies.length} trophées',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Tooltip(
                            message: isExpanded ? 'Replier' : 'Déplier',
                            child: Icon(
                              isExpanded
                                  ? Icons.keyboard_arrow_up_rounded
                                  : Icons.keyboard_arrow_down_rounded,
                              size: 22,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              if (editable) ...[
                const SizedBox(width: 10),
                _GroupToggleButton(
                  label: allEarned ? 'Tout décocher' : 'Tout cocher',
                  onTap: () => onToggleGroup(group, !allEarned),
                ),
              ],
            ],
          ),
          if (isExpanded)
            for (final trophy in trophies)
              _TrophyItem(
                entry: entry,
                trophy: trophy,
                earnedAt: entry.earned[trophy.id],
                masked:
                    trophy.hidden &&
                    !entry.earned.containsKey(trophy.id) &&
                    !revealed.contains(trophy.id),
                expanded: expandedIds.contains(trophy.id),
                onToggle: editable ? () => onToggle(trophy) : null,
                onReveal: () => onReveal(trophy.id),
                onToggleExpand: () => onToggleExpand(trophy.id),
              ),
        ],
      ),
    );
  }
}

class _GroupToggleButton extends StatelessWidget {
  const _GroupToggleButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: const StadiumBorder(side: BorderSide(color: AppColors.border)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _TrophyItem extends StatelessWidget {
  const _TrophyItem({
    required this.entry,
    required this.trophy,
    required this.earnedAt,
    required this.masked,
    required this.expanded,
    required this.onToggle,
    required this.onReveal,
    required this.onToggleExpand,
  });

  final LibraryGame entry;
  final Trophy trophy;
  final DateTime? earnedAt;
  final bool masked;
  final bool expanded;
  final VoidCallback? onToggle;
  final VoidCallback onReveal;
  final VoidCallback onToggleExpand;

  @override
  Widget build(BuildContext context) {
    final earned = earnedAt != null;
    final typeColor = _colorFor(trophy.type);

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Material(
        color: earned
            ? AppColors.surfaceHigh.withValues(alpha: 0.8)
            : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: earned ? typeColor.withValues(alpha: 0.4) : AppColors.border,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            InkWell(
              onTap: onToggle,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _CheckMark(earned: earned, color: typeColor),
                    const SizedBox(width: 11),
                    _TrophyIcon(trophy: trophy, color: typeColor),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  masked ? 'Trophée secret' : trophy.name,
                                  style: TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                    height: 1.25,
                                    color: masked
                                        ? AppColors.textSecondary
                                        : AppColors.textPrimary,
                                    fontStyle: masked
                                        ? FontStyle.italic
                                        : FontStyle.normal,
                                  ),
                                ),
                              ),
                              if (!masked && trophy.rarity != null) ...[
                                const SizedBox(width: 8),
                                _RarityPill(rarity: trophy.rarity!),
                              ],
                            ],
                          ),
                          const SizedBox(height: 4),
                          if (masked)
                            _RevealButton(onPressed: onReveal)
                          else ...[
                            if (trophy.description.isNotEmpty)
                              Text(
                                trophy.description,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  height: 1.4,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            if (earned && earnedAt != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.check_circle_rounded,
                                      size: 13,
                                      color: AppColors.accent,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Obtenu le ${formatDateFr(earnedAt!)}',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.accent,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            if (trophy.hidden)
                              const Padding(
                                padding: EdgeInsets.only(top: 5),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.visibility_off_rounded,
                                      size: 12,
                                      color: AppColors.textMuted,
                                    ),
                                    SizedBox(width: 4),
                                    Text(
                                      'Trophée secret',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ],
                      ),
                    ),
                    if (!masked) ...[
                      const SizedBox(width: 6),
                      _ExpandButton(
                        expanded: expanded,
                        onPressed: onToggleExpand,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (expanded && !masked)
              _TrophyGuidePanel(entry: entry, trophy: trophy),
          ],
        ),
      ),
    );
  }
}

class _ExpandButton extends StatelessWidget {
  const _ExpandButton({required this.expanded, required this.onPressed});

  final bool expanded;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: expanded ? 'Masquer la solution' : 'Voir la solution',
      child: Material(
        color: expanded
            ? AppColors.primary.withValues(alpha: 0.16)
            : AppColors.background.withValues(alpha: 0.4),
        shape: CircleBorder(
          side: BorderSide(
            color: expanded
                ? AppColors.primary.withValues(alpha: 0.5)
                : AppColors.border,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: SizedBox(
            width: 32,
            height: 32,
            child: AnimatedRotation(
              turns: expanded ? 0.5 : 0,
              duration: const Duration(milliseconds: 200),
              child: Icon(
                Icons.expand_more_rounded,
                size: 18,
                color: expanded
                    ? AppColors.primarySoft
                    : AppColors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TrophyGuidePanel extends ConsumerStatefulWidget {
  const _TrophyGuidePanel({required this.entry, required this.trophy});

  final LibraryGame entry;
  final Trophy trophy;

  @override
  ConsumerState<_TrophyGuidePanel> createState() => _TrophyGuidePanelState();
}

class _TrophyGuidePanelState extends ConsumerState<_TrophyGuidePanel> {
  late Future<MatchedGuide?> _future;

  @override
  void initState() {
    super.initState();
    _future = ref.read(guideServiceProvider).guideForGame(widget.entry);
  }

  void _retry() {
    setState(() {
      _future = ref
          .read(guideServiceProvider)
          .guideForGame(widget.entry, forceRefresh: true);
    });
  }

  String _youtubeSearchUrl() {
    final title = widget.entry.game.title;
    final trophyName = widget.trophy.nameEn ?? widget.trophy.name;
    final query = Uri.encodeQueryComponent('$title $trophyName trophy guide');
    return 'https://www.youtube.com/results?search_query=$query';
  }

  @override
  Widget build(BuildContext context) {
    final youtubeSearchUrl = _youtubeSearchUrl();

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Color(0x33000000),
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
      child: FutureBuilder<MatchedGuide?>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Row(
              children: [
                SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                SizedBox(width: 8),
                Text(
                  'Chargement de la solution…',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            );
          }
          if (snapshot.hasError) {
            return Row(
              children: [
                const Expanded(
                  child: Text(
                    'Solution indisponible.',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                TextButton(onPressed: _retry, child: const Text('Réessayer')),
              ],
            );
          }
          final guide = snapshot.data;
          final entry = guide?.entryFor(widget.trophy.id);
          if (guide == null || entry == null) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Aucune solution disponible.',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                _GuideLinks(youtubeSearchUrl: youtubeSearchUrl),
              ],
            );
          }
          return _GuideSolution(
            key: ValueKey('${widget.entry.game.slug}:${widget.trophy.id}'),
            gameSlug: widget.entry.game.slug,
            trophyId: widget.trophy.id,
            guide: guide,
            entry: entry,
            youtubeSearchUrl: youtubeSearchUrl,
          );
        },
      ),
    );
  }
}

class _GuideSolution extends ConsumerStatefulWidget {
  const _GuideSolution({
    super.key,
    required this.gameSlug,
    required this.trophyId,
    required this.guide,
    required this.entry,
    required this.youtubeSearchUrl,
  });

  final String gameSlug;
  final String trophyId;
  final MatchedGuide guide;
  final GuideEntry entry;
  final String youtubeSearchUrl;

  @override
  ConsumerState<_GuideSolution> createState() => _GuideSolutionState();
}

class _GuideSolutionState extends ConsumerState<_GuideSolution> {
  late Future<String> _translation;
  bool _solutionExpanded = false;

  @override
  void initState() {
    super.initState();
    _translation = _startTranslation();
  }

  Future<String> _startTranslation() {
    final source = widget.entry.solution;
    if (source.trim().isEmpty) return Future.value('');
    // Les solutions PSTHC sont déjà en français.
    if (widget.guide.guide.source == GuideSource.psthc) {
      return Future.value(source);
    }
    return ref
        .read(translationServiceProvider)
        .translate(
          cacheKey: translationCacheKey(
            gameSlug: widget.gameSlug,
            trophyId: widget.trophyId,
            source: source,
          ),
          source: source,
        );
  }

  void _retryTranslation() {
    setState(() {
      _translation = _startTranslation();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: _translation,
      builder: (context, snapshot) {
        final translating = snapshot.connectionState != ConnectionState.done;
        final failed = snapshot.hasError;
        final source = widget.entry.solution;
        final solution = translating
            ? ''
            : failed
            ? source
            : (snapshot.data ?? source);
        final isLong =
            solution.length > 320 || '\n'.allMatches(solution).length > 5;
        final collapsed = isLong && !_solutionExpanded;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(
                  Icons.menu_book_rounded,
                  size: 13,
                  color: AppColors.textSecondary,
                ),
                SizedBox(width: 5),
                Text(
                  'SOLUTION',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.1,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (translating)
              const Row(
                children: [
                  SizedBox(
                    width: 12,
                    height: 12,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Traduction en cours…',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              )
            else if (solution.isEmpty)
              const Text(
                'Aucune solution disponible.',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              )
            else ...[
              Text(
                solution,
                maxLines: collapsed ? 6 : null,
                overflow: collapsed ? TextOverflow.ellipsis : TextOverflow.clip,
                style: const TextStyle(
                  fontSize: 12.5,
                  height: 1.45,
                  color: Color(0xFFD6DCE8),
                ),
              ),
              if (isLong)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: TextButton(
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(0, 32),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: () =>
                        setState(() => _solutionExpanded = !_solutionExpanded),
                    child: Text(
                      _solutionExpanded
                          ? 'Réduire la solution'
                          : 'Afficher toute la solution',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              if (failed)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: TextButton(
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(0, 32),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: _retryTranslation,
                    child: const Text(
                      'Réessayer la traduction',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
            ],
            if (widget.entry.videoIds.isNotEmpty) ...[
              const SizedBox(height: 10),
              const Text(
                'VIDÉOS',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.1,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final id in widget.entry.videoIds)
                    _VideoThumbnail(
                      videoId: id,
                      url: 'https://www.youtube.com/watch?v=$id',
                    ),
                ],
              ),
            ],
            const SizedBox(height: 10),
            _GuideLinks(
              guideUrl: widget.guide.guide.url,
              youtubeSearchUrl: widget.youtubeSearchUrl,
            ),
          ],
        );
      },
    );
  }
}

class _VideoThumbnail extends StatelessWidget {
  const _VideoThumbnail({required this.videoId, required this.url});

  final String videoId;
  final String url;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.background.withValues(alpha: 0.5),
      borderRadius: BorderRadius.circular(10),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _openUrl(url),
        child: SizedBox(
          width: 112,
          height: 63,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.network(
                'https://i.ytimg.com/vi/$videoId/mqdefault.jpg',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    const ColoredBox(color: AppColors.surfaceHigh),
              ),
              const Center(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    shape: BoxShape.circle,
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(6),
                    child: Icon(
                      Icons.play_arrow_rounded,
                      size: 18,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GuideLinks extends StatelessWidget {
  const _GuideLinks({this.guideUrl, required this.youtubeSearchUrl});

  final String? guideUrl;
  final String youtubeSearchUrl;

  @override
  Widget build(BuildContext context) {
    final url = guideUrl;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        if (url != null && url.isNotEmpty)
          _LinkPill(
            icon: Icons.open_in_new_rounded,
            label: 'Guide complet',
            onTap: () => _openUrl(url),
          ),
        _LinkPill(
          icon: Icons.play_circle_outline_rounded,
          label: 'Chercher sur YouTube',
          onTap: () => _openUrl(youtubeSearchUrl),
        ),
      ],
    );
  }
}

class _LinkPill extends StatelessWidget {
  const _LinkPill({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.background.withValues(alpha: 0.5),
      shape: const StadiumBorder(side: BorderSide(color: AppColors.border)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 13, color: AppColors.primarySoft),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> _openUrl(String url) async {
  final uri = Uri.tryParse(url);
  if (uri == null) return;
  try {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    // Ouverture impossible : le lien reste affiché pour l'utilisateur.
  }
}

class _CheckMark extends StatelessWidget {
  const _CheckMark({required this.earned, required this.color});

  final bool earned;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      margin: const EdgeInsets.only(top: 1),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: earned ? color : Colors.transparent,
        border: Border.all(
          color: earned ? color : AppColors.textMuted,
          width: 2,
        ),
      ),
      child: earned
          ? const Icon(
              Icons.check_rounded,
              size: 14,
              color: AppColors.background,
            )
          : null,
    );
  }
}

class _TrophyIcon extends StatelessWidget {
  const _TrophyIcon({required this.trophy, required this.color});

  final Trophy trophy;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final icon = trophy.icon;

    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: AppColors.background.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      alignment: Alignment.center,
      child: icon == null || icon.isEmpty
          ? Icon(Icons.emoji_events_rounded, size: 22, color: color)
          : ClipRRect(
              borderRadius: BorderRadius.circular(9),
              child: Image.network(
                icon,
                width: 38,
                height: 38,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => Icon(
                  Icons.emoji_events_rounded,
                  size: 22,
                  color: color.withValues(alpha: 0.7),
                ),
              ),
            ),
    );
  }
}

class _RevealButton extends StatelessWidget {
  const _RevealButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.background.withValues(alpha: 0.5),
      shape: const StadiumBorder(side: BorderSide(color: AppColors.border)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.visibility_rounded,
                size: 14,
                color: AppColors.primarySoft,
              ),
              SizedBox(width: 5),
              Text(
                'Révéler',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primarySoft,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RarityPill extends StatelessWidget {
  const _RarityPill({required this.rarity});

  final double rarity;

  @override
  Widget build(BuildContext context) {
    final color = _rarityColor(rarity);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        '${formatDecimalFr(rarity)} % · ${_rarityLabel(rarity)}',
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

String _rarityLabel(double rarity) {
  if (rarity < 5) return 'Ultra rare';
  if (rarity < 20) return 'Très rare';
  if (rarity < 50) return 'Rare';
  return 'Commun';
}

Color _rarityColor(double rarity) {
  if (rarity < 5) return const Color(0xFFFFB27A);
  if (rarity < 20) return const Color(0xFFC4A1FF);
  if (rarity < 50) return const Color(0xFF74B3FF);
  return AppColors.textSecondary;
}

Color _colorFor(TrophyType type) {
  return switch (type) {
    TrophyType.platinum => AppColors.platinum,
    TrophyType.gold => AppColors.gold,
    TrophyType.silver => AppColors.silver,
    TrophyType.bronze => AppColors.bronze,
  };
}
