import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/responsive_helper.dart';
import '../../domain/engines/currency_converter.dart';
import '../../domain/engines/unit_converter.dart';
import '../../domain/providers/app_providers.dart';

class ConverterScreen extends ConsumerStatefulWidget {
  const ConverterScreen({super.key});

  @override
  ConsumerState<ConverterScreen> createState() => _ConverterScreenState();
}

class _ConverterScreenState extends ConsumerState<ConverterScreen> {
  late TextEditingController _valueCtrl;
  String _mode = 'Currency'; // 'Currency' or 'Unit'

  @override
  void initState() {
    super.initState();
    _valueCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _valueCtrl.dispose();
    super.dispose();
  }

  void _convertCurrency() {
    final state = ref.read(currencyProvider);
    final v = double.tryParse(_valueCtrl.text);
    if (v == null) {
      ref.read(currencyProvider.notifier).setResult('Enter a valid number');
      return;
    }
    final result = CurrencyConverter.convert(v, state.fromCurrency, state.toCurrency);
    if (result == null) {
      ref.read(currencyProvider.notifier).setResult('Error fetching rates');
    } else {
      ref.read(currencyProvider.notifier).setResult(
          CurrencyConverter.format(result, state.toCurrency));
    }
  }

  void _convertUnit() {
    final state = ref.read(converterProvider);
    final v = double.tryParse(_valueCtrl.text);
    if (v == null) {
      ref.read(converterProvider.notifier).setResult('Enter a valid number');
      return;
    }
    final result = UnitConverter.convert(v, state.fromUnit, state.toUnit);
    if (result == null) {
      ref.read(converterProvider.notifier).setResult(
          'Cannot convert ${state.fromUnit} → ${state.toUnit}');
    } else {
      // Find proper name for unit symbol
      String toSymbol = state.toUnit;
      for (final name in UnitConverter.allCategories[state.selectedCategory]!.keys) {
        if (UnitConverter.allCategories[state.selectedCategory]![name] == state.toUnit) {
          toSymbol = name.split(' ').last.replaceAll(RegExp(r'[()]'), '');
          break;
        }
      }
      ref.read(converterProvider.notifier).setResult(
          '${UnitConverter.format(result)} $toSymbol');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final padding = ResponsiveHelper.screenPadding(context);
    final isWide = ResponsiveHelper.isWide(context);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: padding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              Text(
                'Converters',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Currency and comprehensive unit conversions',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                ),
              ),
              const SizedBox(height: 20),

              // ── Mode Switcher ────────────────────────────────────────
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: theme.dividerColor,
                  ),
                ),
                child: Row(
                  children: [
                    _ModeTab(
                      title: 'Currency',
                      icon: Icons.currency_exchange_rounded,
                      isSelected: _mode == 'Currency',
                      onTap: () {
                        setState(() {
                          _mode = 'Currency';
                          _valueCtrl.clear();
                        });
                        ref.read(currencyProvider.notifier).setResult('');
                      },
                    ),
                    _ModeTab(
                      title: 'Units',
                      icon: Icons.straighten_rounded,
                      isSelected: _mode == 'Unit',
                      onTap: () {
                        setState(() {
                          _mode = 'Unit';
                          _valueCtrl.clear();
                        });
                        ref.read(converterProvider.notifier).setResult('');
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: _mode == 'Currency'
                    ? _buildCurrencyConverter(context, isWide)
                    : _buildUnitConverter(context, isWide),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCurrencyConverter(BuildContext context, bool isWide) {
    final state = ref.watch(currencyProvider);
    final theme = Theme.of(context);

    // Filter to only popular currencies for the dropdown to keep it clean,
    // though the engine supports 50+. We'll just show all.
    final allCodes = CurrencyConverter.allCodes;

    return Column(
      key: const ValueKey('currency'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          elevation: 4,
          shadowColor: AppColors.catCurrency.withValues(alpha: 0.2),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                if (isWide)
                  Row(
                    children: [
                      Expanded(
                        child: _CurrencyDropdown(
                          label: 'From',
                          value: state.fromCurrency,
                          codes: allCodes,
                          onChanged: (c) =>
                              ref.read(currencyProvider.notifier).setFrom(c!),
                        ),
                      ),
                      _SwapButton(
                        color: AppColors.catCurrency,
                        onTap: () {
                          ref.read(currencyProvider.notifier).setFrom(state.toCurrency);
                          ref.read(currencyProvider.notifier).setTo(state.fromCurrency);
                        },
                        horizontal: true,
                      ),
                      Expanded(
                        child: _CurrencyDropdown(
                          label: 'To',
                          value: state.toCurrency,
                          codes: allCodes,
                          onChanged: (c) =>
                              ref.read(currencyProvider.notifier).setTo(c!),
                        ),
                      ),
                    ],
                  )
                else
                  Column(
                    children: [
                      _CurrencyDropdown(
                        label: 'From',
                        value: state.fromCurrency,
                        codes: allCodes,
                        onChanged: (c) =>
                            ref.read(currencyProvider.notifier).setFrom(c!),
                      ),
                      const SizedBox(height: 8),
                      _SwapButton(
                        color: AppColors.catCurrency,
                        onTap: () {
                          ref.read(currencyProvider.notifier).setFrom(state.toCurrency);
                          ref.read(currencyProvider.notifier).setTo(state.fromCurrency);
                        },
                        horizontal: false,
                      ),
                      const SizedBox(height: 8),
                      _CurrencyDropdown(
                        label: 'To',
                        value: state.toCurrency,
                        codes: allCodes,
                        onChanged: (c) =>
                            ref.read(currencyProvider.notifier).setTo(c!),
                      ),
                    ],
                  ),
                const SizedBox(height: 20),
                TextField(
                  controller: _valueCtrl,
                  onSubmitted: (_) => _convertCurrency(),
                  onChanged: (v) => ref.read(currencyProvider.notifier).setInput(v),
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: 'Amount',
                    prefixIcon: const Icon(Icons.attach_money_rounded),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.calculate_rounded,
                          color: AppColors.catCurrency),
                      onPressed: _convertCurrency,
                    ),
                  ),
                  textInputAction: TextInputAction.done,
                ),
              ],
            ),
          ),
        ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.05),
        if (state.result.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 24),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.catCurrency, AppColors.success],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.catCurrency.withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  )
                ],
              ),
              child: Column(
                children: [
                  Text(
                    'Converted Amount',
                    style: theme.textTheme.titleSmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.8)),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    state.result,
                    style: theme.textTheme.displaySmall?.copyWith(
                        color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '1 ${state.fromCurrency} = ${CurrencyConverter.getRate(state.fromCurrency, state.toCurrency)?.toStringAsFixed(4) ?? "?"} ${state.toCurrency}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.9)),
                  ),
                ],
              ),
            ).animate().scale(curve: Curves.easeOutBack, duration: 400.ms),
          ),
      ],
    );
  }

  Widget _buildUnitConverter(BuildContext context, bool isWide) {
    final state = ref.watch(converterProvider);
    final theme = Theme.of(context);
    final categories = UnitConverter.allCategories;
    final currentUnits = categories[state.selectedCategory] ?? {};

    return Column(
      key: const ValueKey('unit'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Category Selector
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: categories.keys.map((cat) {
              final selected = cat == state.selectedCategory;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: GestureDetector(
                  onTap: () {
                    ref.read(converterProvider.notifier).setCategory(cat);
                    final units = categories[cat]!.values.toList();
                    if (units.length >= 2) {
                      ref.read(converterProvider.notifier).setFrom(units[0]);
                      ref.read(converterProvider.notifier).setTo(units[1]);
                    }
                  },
                  child: AnimatedContainer(
                    duration: 200.ms,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      gradient: selected
                          ? const LinearGradient(
                              colors: [
                                AppColors.catConverter,
                                AppColors.info,
                              ],
                            )
                          : null,
                      color: selected ? null : Colors.transparent,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: selected
                            ? Colors.transparent
                            : theme.dividerColor,
                      ),
                    ),
                    child: Text(
                      _categoryIcon(cat) + ' ' + cat,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.normal,
                        color: selected ? Colors.white : null,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 24),

        // Converter Card
        Card(
          elevation: 4,
          shadowColor: AppColors.catConverter.withValues(alpha: 0.2),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                if (isWide)
                  Row(
                    children: [
                      Expanded(
                        child: _UnitDropdown(
                          label: 'From',
                          value: state.fromUnit,
                          unitsMap: currentUnits,
                          onChanged: (u) =>
                              ref.read(converterProvider.notifier).setFrom(u!),
                        ),
                      ),
                      _SwapButton(
                        color: AppColors.catConverter,
                        onTap: () {
                          ref.read(converterProvider.notifier).setFrom(state.toUnit);
                          ref.read(converterProvider.notifier).setTo(state.fromUnit);
                        },
                        horizontal: true,
                      ),
                      Expanded(
                        child: _UnitDropdown(
                          label: 'To',
                          value: state.toUnit,
                          unitsMap: currentUnits,
                          onChanged: (u) =>
                              ref.read(converterProvider.notifier).setTo(u!),
                        ),
                      ),
                    ],
                  )
                else
                  Column(
                    children: [
                      _UnitDropdown(
                        label: 'From',
                        value: state.fromUnit,
                        unitsMap: currentUnits,
                        onChanged: (u) =>
                            ref.read(converterProvider.notifier).setFrom(u!),
                      ),
                      const SizedBox(height: 8),
                      _SwapButton(
                        color: AppColors.catConverter,
                        onTap: () {
                          ref.read(converterProvider.notifier).setFrom(state.toUnit);
                          ref.read(converterProvider.notifier).setTo(state.fromUnit);
                        },
                        horizontal: false,
                      ),
                      const SizedBox(height: 8),
                      _UnitDropdown(
                        label: 'To',
                        value: state.toUnit,
                        unitsMap: currentUnits,
                        onChanged: (u) =>
                            ref.read(converterProvider.notifier).setTo(u!),
                      ),
                    ],
                  ),
                const SizedBox(height: 20),
                TextField(
                  controller: _valueCtrl,
                  onSubmitted: (_) => _convertUnit(),
                  onChanged: (v) =>
                      ref.read(converterProvider.notifier).setInput(v),
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: 'Value',
                    prefixIcon: const Icon(Icons.numbers_rounded),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.calculate_rounded,
                          color: AppColors.catConverter),
                      onPressed: _convertUnit,
                    ),
                  ),
                  textInputAction: TextInputAction.done,
                ),
              ],
            ),
          ),
        ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.05),

        if (state.result.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 24),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.catConverter, AppColors.info],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.catConverter.withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  )
                ],
              ),
              child: Column(
                children: [
                  Text(
                    'Result',
                    style: theme.textTheme.titleSmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.8)),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    state.result,
                    style: theme.textTheme.headlineMedium?.copyWith(
                        color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ).animate().scale(curve: Curves.easeOutBack, duration: 400.ms),
          ),
      ],
    );
  }

  String _categoryIcon(String cat) {
    switch (cat) {
      case 'Length':
        return '📏';
      case 'Weight':
        return '⚖️';
      case 'Volume':
        return '💧';
      case 'Temperature':
        return '🌡️';
      case 'Speed':
        return '🚀';
      case 'Time':
        return '⏱️';
      case 'Area':
        return '📐';
      case 'Storage':
        return '💾';
      case 'Energy':
        return '⚡';
      case 'Pressure':
        return '🗜️';
      default:
        return '🔄';
    }
  }
}

class _ModeTab extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _ModeTab({
    required this.title,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? theme.colorScheme.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    )
                  ]
                : [],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: isSelected ? AppColors.primary : theme.disabledColor,
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected
                      ? theme.colorScheme.onSurface
                      : theme.disabledColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SwapButton extends StatelessWidget {
  final Color color;
  final VoidCallback onTap;
  final bool horizontal;

  const _SwapButton({
    required this.color,
    required this.onTap,
    required this.horizontal,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: horizontal ? 12 : 0,
        vertical: horizontal ? 0 : 0,
      ),
      child: Align(
        alignment: Alignment.center,
        child: IconButton.filled(
          onPressed: onTap,
          icon: Icon(
              horizontal ? Icons.swap_horiz_rounded : Icons.swap_vert_rounded),
          style: IconButton.styleFrom(
            backgroundColor: color.withValues(alpha: 0.15),
            foregroundColor: color,
          ),
        ),
      ),
    );
  }
}

class _CurrencyDropdown extends StatelessWidget {
  final String label;
  final String value;
  final List<String> codes;
  final ValueChanged<String?> onChanged;

  const _CurrencyDropdown({
    required this.label,
    required this.value,
    required this.codes,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    // Ensure value exists
    final val = codes.contains(value) ? value : codes.first;
    return DropdownButtonFormField<String>(
      value: val,
      decoration: InputDecoration(
        labelText: label,
      ),
      isExpanded: true,
      items: codes.map((c) {
        final meta = CurrencyConverter.currencyMeta[c];
        final flag = meta?.$3 ?? '🌎';
        final name = meta?.$1 ?? c;
        return DropdownMenuItem(
          value: c,
          child: Text(
            '$flag $c - $name',
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 14),
          ),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }
}

class _UnitDropdown extends StatelessWidget {
  final String label;
  final String value;
  final Map<String, String> unitsMap;
  final ValueChanged<String?> onChanged;

  const _UnitDropdown({
    required this.label,
    required this.value,
    required this.unitsMap,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    // Ensure value exists
    final val = unitsMap.values.contains(value) ? value : unitsMap.values.first;
    return DropdownButtonFormField<String>(
      value: val,
      decoration: InputDecoration(
        labelText: label,
      ),
      isExpanded: true,
      items: unitsMap.entries.map((e) {
        return DropdownMenuItem(
          value: e.value,
          child: Text(
            e.key,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 14),
          ),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }
}
