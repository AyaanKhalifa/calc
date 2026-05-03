import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../data/models/calculation_record.dart';

class HistoryTileWidget extends StatelessWidget {
  final CalculationRecord record;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const HistoryTileWidget({
    super.key,
    required this.record,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Dismissible(
      key: Key(record.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: AppColors.error.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_rounded, color: AppColors.error),
      ),
      onDismissed: (_) => onDelete(),
      child: Card(
        margin: const EdgeInsets.only(bottom: 10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top row: intent badge + timestamp
                Row(
                  children: [
                    _IntentBadge(intent: record.intent),
                    const Spacer(),
                    if (record.isModified)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.modifiedBadge.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.edit_rounded,
                                size: 10, color: AppColors.modifiedBadge),
                            const SizedBox(width: 4),
                            const Text(
                              'Modified',
                              style: TextStyle(
                                fontSize: 10,
                                color: AppColors.modifiedBadge,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(width: 8),
                    Text(
                      _formatTime(record.timestamp),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                // Input
                Text(
                  record.input,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                // Formula
                if (record.parsedFormula.isNotEmpty)
                  Text(
                    record.parsedFormula,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.primary.withValues(alpha: 0.8),
                      fontFamily: 'monospace',
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                const SizedBox(height: 8),
                // Result row
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'System',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                            ),
                          ),
                          Text(
                            record.systemResult,
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: AppColors.systemResult,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    if (record.isModified) ...[
                      const SizedBox(width: 16),
                      const Icon(Icons.arrow_forward_rounded,
                          size: 14, color: AppColors.modifiedBadge),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'User',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: AppColors.modifiedBadge.withValues(alpha: 0.7),
                              ),
                            ),
                            Text(
                              record.finalResult,
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: AppColors.userResult,
                                fontWeight: FontWeight.w700,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                    // Tap to reuse indicator
                    Icon(
                      Icons.north_west_rounded,
                      size: 16,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.25),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return DateFormat('d MMM').format(dt);
  }
}

class _IntentBadge extends StatelessWidget {
  final IntentType intent;
  const _IntentBadge({required this.intent});

  @override
  Widget build(BuildContext context) {
    final (color, icon) = _intentStyle(intent);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: color),
          const SizedBox(width: 4),
          Text(
            _intentLabel(intent),
            style: TextStyle(
              fontSize: 10,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  (Color, IconData) _intentStyle(IntentType intent) {
    switch (intent) {
      case IntentType.math:
        return (AppColors.primary, Icons.functions_rounded);
      case IntentType.unitConversion:
        return (AppColors.info, Icons.swap_horiz_rounded);
      case IntentType.age:
        return (AppColors.success, Icons.cake_rounded);
      case IntentType.simpleInterest:
      case IntentType.compoundInterest:
        return (AppColors.warning, Icons.percent_rounded);
      case IntentType.bmi:
        return (Colors.teal, Icons.monitor_weight_rounded);
      case IntentType.dateDiff:
        return (Colors.deepPurple, Icons.date_range_rounded);
      default:
        return (AppColors.accent, Icons.auto_awesome_rounded);
    }
  }

  String _intentLabel(IntentType intent) {
    switch (intent) {
      case IntentType.math:
        return 'Math';
      case IntentType.unitConversion:
        return 'Convert';
      case IntentType.age:
        return 'Age';
      case IntentType.simpleInterest:
        return 'SI';
      case IntentType.compoundInterest:
        return 'CI';
      case IntentType.bmi:
        return 'BMI';
      case IntentType.dateDiff:
        return 'Date';
      default:
        return 'Calc';
    }
  }
}
