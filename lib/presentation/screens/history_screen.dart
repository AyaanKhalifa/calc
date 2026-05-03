import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/responsive_helper.dart';
import '../../data/models/calculation_record.dart';
import '../../domain/providers/app_providers.dart';
import '../widgets/history_tile_widget.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyState = ref.watch(historyProvider);
    final records = historyState.filtered;
    final padding = ResponsiveHelper.screenPadding(context);
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // ── Top bar ────────────────────────────────────────────────
            Padding(
              padding: padding.copyWith(bottom: 0),
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        'History',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${records.length}',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const Spacer(),
                      if (historyState.records.isNotEmpty)
                        IconButton(
                          icon:
                              const Icon(Icons.delete_sweep_rounded, size: 22),
                          tooltip: 'Delete all',
                          color: AppColors.error,
                          onPressed: () =>
                              _confirmDeleteAll(context, ref),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Search bar
                  TextField(
                    onChanged: (q) =>
                        ref.read(historyProvider.notifier).search(q),
                    decoration: const InputDecoration(
                      hintText: 'Search history…',
                      prefixIcon: Icon(Icons.search_rounded),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Filter chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _FilterChip(
                          label: 'All',
                          selected:
                              historyState.filter == HistoryFilter.all,
                          onTap: () => ref
                              .read(historyProvider.notifier)
                              .setFilter(HistoryFilter.all),
                        ),
                        const SizedBox(width: 8),
                        _FilterChip(
                          label: 'Modified only',
                          icon: Icons.edit_rounded,
                          selected:
                              historyState.filter == HistoryFilter.modified,
                          onTap: () => ref
                              .read(historyProvider.notifier)
                              .setFilter(HistoryFilter.modified),
                          activeColor: AppColors.modifiedBadge,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),

            // ── List ───────────────────────────────────────────────────
            Expanded(
              child: records.isEmpty
                  ? _EmptyState(
                      isSearch: historyState.searchQuery.isNotEmpty ||
                          historyState.filter != HistoryFilter.all,
                    )
                  : ListView.builder(
                      padding: EdgeInsets.fromLTRB(
                          padding.left, 4, padding.right, padding.bottom + 16),
                      itemCount: records.length,
                      itemBuilder: (ctx, i) {
                        final rec = records[i];
                        return HistoryTileWidget(
                          record: rec,
                          onDelete: () => ref
                              .read(historyProvider.notifier)
                              .deleteRecord(rec.id),
                          onTap: () {
                            // Reuse in Magic mode
                            ref
                                .read(magicInputProvider.notifier)
                                .loadFromHistory(rec);
                            ref.read(selectedTabProvider.notifier).state = 0;
                          },
                        ).animate(delay: (i * 40).ms).fadeIn().slideX(
                              begin: 0.04,
                              end: 0,
                              duration: 250.ms,
                            );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDeleteAll(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete all history?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: Navigator.of(ctx).pop,
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: AppColors.error),
            onPressed: () {
              ref.read(historyProvider.notifier).deleteAll();
              Navigator.of(ctx).pop();
            },
            child: const Text('Delete All'),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool selected;
  final VoidCallback onTap;
  final Color activeColor;

  const _FilterChip({
    required this.label,
    this.icon,
    required this.selected,
    required this.onTap,
    this.activeColor = AppColors.primary,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: 200.ms,
        padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? activeColor.withValues(alpha: 0.15)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? activeColor : Colors.grey.withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 13, color: selected ? activeColor : null),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight:
                    selected ? FontWeight.w600 : FontWeight.normal,
                color: selected ? activeColor : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final bool isSearch;
  const _EmptyState({required this.isSearch});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isSearch
                ? Icons.search_off_rounded
                : Icons.history_rounded,
            size: 64,
            color: theme.colorScheme.onSurface.withValues(alpha: 0.2),
          ),
          const SizedBox(height: 16),
          Text(
            isSearch ? 'No matching records' : 'No history yet',
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
            ),
          ),
          if (!isSearch) ...[
            const SizedBox(height: 8),
            Text(
              'Your calculations will appear here',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.35),
              ),
            ),
          ],
        ],
      ),
    ).animate().fadeIn(duration: 400.ms);
  }
}
