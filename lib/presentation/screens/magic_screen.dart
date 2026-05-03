import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/responsive_helper.dart';
import '../../domain/providers/app_providers.dart';
import '../widgets/magic_result_card.dart';

class MagicScreen extends ConsumerStatefulWidget {
  const MagicScreen({super.key});

  @override
  ConsumerState<MagicScreen> createState() => _MagicScreenState();
}

class _MagicScreenState extends ConsumerState<MagicScreen> {
  late TextEditingController _inputCtrl;
  late FocusNode _focusNode;

  // Quick examples the user can tap
  static const _examples = [
    '2 + 3 * 4',
    '10 km to meter',
    'age from 1 jan 1995',
    'simple interest 50000 8% 3 years',
    'bmi 70kg 175cm',
    'sqrt(144)',
    '100 celsius to fahrenheit',
    'compound interest 100000 6% 5 years',
    'days from 1 jan 2020 to today',
  ];

  @override
  void initState() {
    super.initState();
    _inputCtrl = TextEditingController();
    _focusNode = FocusNode();
  }

  @override
  void dispose() {
    _inputCtrl.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onCalculate(String value) {
    if (value.trim().isEmpty) return;
    ref.read(magicInputProvider.notifier).calculate(value);
  }

  void _onExampleTap(String example) {
    _inputCtrl.text = example;
    ref.read(magicInputProvider.notifier).setInput(example);
    _onCalculate(example);
    _focusNode.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final magicState = ref.watch(magicInputProvider);
    final theme = Theme.of(context);
    final isWide = ResponsiveHelper.isWide(context);
    final padding = ResponsiveHelper.screenPadding(context);

    // Sync input controller with state (e.g. loaded from history)
    if (_inputCtrl.text != magicState.input && magicState.input.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _inputCtrl.text = magicState.input;
      });
    }

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: padding,
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  const SizedBox(height: 8),

                  // ── Header ────────────────────────────────────────────
                  _Header(isWide: isWide),
                  const SizedBox(height: 24),

                  // ── Magic Input ───────────────────────────────────────
                  _MagicInputField(
                    controller: _inputCtrl,
                    focusNode: _focusNode,
                    onSubmit: _onCalculate,
                    onChanged: (v) =>
                        ref.read(magicInputProvider.notifier).setInput(v),
                  ),
                  const SizedBox(height: 16),

                  // ── Quick Examples ────────────────────────────────────
                  if (!magicState.hasResult) ...[
                    _QuickExamples(
                      examples: _examples,
                      onTap: _onExampleTap,
                    ),
                    const SizedBox(height: 16),
                  ],

                  // ── Error state ───────────────────────────────────────
                  if (magicState.result != null && magicState.result!.isError)
                    _ErrorCard(message: magicState.result!.error!)
                        .animate()
                        .fadeIn(duration: 200.ms),

                  // ── Result Card ───────────────────────────────────────
                  if (magicState.hasResult)
                    MagicResultCard(
                      result: magicState.result!,
                      editableResult: magicState.editableResult,
                      isModified: magicState.isModified,
                      onResultChanged: (v) => ref
                          .read(magicInputProvider.notifier)
                          .updateEditableResult(v),
                      onSave: () async {
                        await ref
                            .read(magicInputProvider.notifier)
                            .saveToHistory();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text('✓ Saved to history'),
                              backgroundColor: AppColors.success,
                              duration: const Duration(seconds: 2),
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          );
                        }
                      },
                    ),

                  const SizedBox(height: 32),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Header ─────────────────────────────────────────────────────────────────────
class _Header extends ConsumerWidget {
  final bool isWide;
  const _Header({required this.isWide});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ShaderMask(
              shaderCallback: (bounds) => const LinearGradient(
                colors: [
                  AppColors.magicGradientStart,
                  AppColors.magicGradientEnd,
                ],
              ).createShader(bounds),
              child: Text(
                '✨ Magic Calc',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
            Text(
              'Type Anything, Get the Answer',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
              ),
            ),
          ],
        ),
        const Spacer(),
        // Theme toggle (only visible when not on wide — wide layout has sidebar)
        if (!isWide)
          IconButton(
            icon: Icon(
              ref.watch(themeModeProvider) == ThemeMode.dark
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_rounded,
            ),
            onPressed: () => ref.read(themeModeProvider.notifier).toggle(),
          ),
      ],
    );
  }
}

// ── Magic Input Field ──────────────────────────────────────────────────────────
class _MagicInputField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onSubmit;
  final ValueChanged<String> onChanged;

  const _MagicInputField({
    required this.controller,
    required this.focusNode,
    required this.onSubmit,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [
            AppColors.magicGradientStart.withValues(alpha: isDark ? 0.2 : 0.1),
            AppColors.magicGradientEnd.withValues(alpha: isDark ? 0.1 : 0.05),
          ],
        ),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.3),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.15),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        onSubmitted: onSubmit,
        onChanged: onChanged,
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w500,
        ),
        decoration: InputDecoration(
          hintText: '2 + 3  •  10 km to m  •  age from 1990  •  si 5000 5% 2yr',
          hintStyle: TextStyle(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.35),
            fontSize: 13,
          ),
          fillColor: Colors.transparent,
          prefixIcon: const Padding(
            padding: EdgeInsets.only(left: 16, right: 8),
            child: Icon(
              Icons.auto_awesome_rounded,
              color: AppColors.primary,
            ),
          ),
          prefixIconConstraints:
              const BoxConstraints(minWidth: 50, minHeight: 50),
          suffixIcon: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.send_rounded, color: AppColors.primary),
                onPressed: () => onSubmit(controller.text),
                tooltip: 'Calculate',
              ),
              IconButton(
                icon: Icon(
                  Icons.clear_rounded,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                ),
                onPressed: () {
                  controller.clear();
                  onChanged('');
                },
                tooltip: 'Clear',
              ),
            ],
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 18,
          ),
        ),
        textInputAction: TextInputAction.go,
        maxLines: 2,
        minLines: 1,
      ),
    );
  }
}

// ── Quick Examples ─────────────────────────────────────────────────────────────
class _QuickExamples extends StatelessWidget {
  final List<String> examples;
  final ValueChanged<String> onTap;

  const _QuickExamples({required this.examples, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Try these examples',
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: examples
              .map(
                (ex) => ActionChip(
                  label: Text(
                    ex,
                    style: const TextStyle(fontSize: 12),
                  ),
                  onPressed: () => onTap(ex),
                  backgroundColor:
                      AppColors.primary.withValues(alpha: 0.08),
                  side: BorderSide(
                    color: AppColors.primary.withValues(alpha: 0.2),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 4),
                ),
              )
              .toList(),
        ),
      ],
    )
        .animate()
        .fadeIn(delay: 100.ms, duration: 300.ms)
        .slideY(begin: 0.05, end: 0);
  }
}

// ── Error Card ─────────────────────────────────────────────────────────────────
class _ErrorCard extends StatelessWidget {
  final String message;
  const _ErrorCard({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border:
            Border.all(color: AppColors.error.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded,
              color: AppColors.error, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }
}
