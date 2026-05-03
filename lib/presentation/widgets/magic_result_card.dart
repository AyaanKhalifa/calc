import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/constants/app_colors.dart';
import '../../domain/engines/magic_engine.dart';

class MagicResultCard extends StatefulWidget {
  final MagicResult result;
  final String editableResult;
  final bool isModified;
  final ValueChanged<String> onResultChanged;
  final VoidCallback onSave;

  const MagicResultCard({
    super.key,
    required this.result,
    required this.editableResult,
    required this.isModified,
    required this.onResultChanged,
    required this.onSave,
  });

  @override
  State<MagicResultCard> createState() => _MagicResultCardState();
}

class _MagicResultCardState extends State<MagicResultCard> {
  late TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.editableResult);
  }

  @override
  void didUpdateWidget(MagicResultCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.editableResult != widget.editableResult &&
        _ctrl.text != widget.editableResult) {
      _ctrl.text = widget.editableResult;
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: widget.isModified
                ? AppColors.modifiedBadge.withValues(alpha: 0.5)
                : AppColors.primary.withValues(alpha: 0.2),
            width: 1.5,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header row
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          AppColors.magicGradientStart,
                          AppColors.magicGradientEnd
                        ],
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      widget.result.intent.name.toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (widget.isModified)
                    Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.modifiedBadge.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.edit_rounded,
                              size: 12, color: AppColors.modifiedBadge),
                          const SizedBox(width: 4),
                          const Text(
                            'User Modified',
                            style: TextStyle(
                              color: AppColors.modifiedBadge,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),

              // Formula
              Text(
                'Formula',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.darkBackground.withValues(alpha: 0.5)
                      : AppColors.lightBackground,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  widget.result.formula,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontFamily: 'monospace',
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // System Result
              Text(
                'System Result',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.systemResult.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  widget.result.result,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: AppColors.systemResult,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Breakdown
              if (widget.result.breakdown.isNotEmpty) ...[
                _BreakdownSection(breakdown: widget.result.breakdown),
                const SizedBox(height: 16),
              ],

              // Editable Final Result
              Text(
                'Final Result (editable)',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 4),
              TextField(
                controller: _ctrl,
                onChanged: widget.onResultChanged,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: widget.isModified
                      ? AppColors.userResult
                      : theme.colorScheme.onSurface,
                  fontWeight: FontWeight.w700,
                ),
                decoration: InputDecoration(
                  hintText: 'Override the result…',
                  fillColor: widget.isModified
                      ? AppColors.modifiedBadge.withValues(alpha: 0.06)
                      : null,
                  suffixIcon: widget.isModified
                      ? IconButton(
                          icon: const Icon(Icons.undo_rounded,
                              color: AppColors.modifiedBadge),
                          tooltip: 'Reset to system result',
                          onPressed: () {
                            _ctrl.text = widget.result.result;
                            widget.onResultChanged(widget.result.result);
                          },
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 16),

              // Save button
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: widget.onSave,
                      icon: const Icon(Icons.save_rounded, size: 18),
                      label: const Text('Save to History'),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  // Copy button
                  IconButton.filled(
                    onPressed: () {
                      Clipboard.setData(
                          ClipboardData(text: _ctrl.text));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Copied to clipboard'),
                          duration: Duration(seconds: 1),
                        ),
                      );
                    },
                    icon: const Icon(Icons.copy_rounded),
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.primary.withValues(alpha: 0.15),
                      foregroundColor: AppColors.primary,
                    ),
                    tooltip: 'Copy result',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 300.ms)
        .slideY(begin: 0.1, end: 0, duration: 300.ms, curve: Curves.easeOut);
  }
}

class _BreakdownSection extends StatefulWidget {
  final Map<String, String> breakdown;
  const _BreakdownSection({required this.breakdown});

  @override
  State<_BreakdownSection> createState() => _BreakdownSectionState();
}

class _BreakdownSectionState extends State<_BreakdownSection> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () => setState(() => _expanded = !_expanded),
          child: Row(
            children: [
              Text(
                'Breakdown',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                _expanded
                    ? Icons.expand_less_rounded
                    : Icons.expand_more_rounded,
                size: 16,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
              ),
            ],
          ),
        ),
        if (_expanded) ...[
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.1),
              ),
            ),
            child: Column(
              children: widget.breakdown.entries
                  .map(
                    (e) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        children: [
                          Text(
                            e.key,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                            ),
                          ),
                          const Spacer(),
                          Text(
                            e.value,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ],
    );
  }
}
