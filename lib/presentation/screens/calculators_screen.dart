import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/responsive_helper.dart';
import '../../domain/engines/calculators.dart';

class CalculatorsScreen extends ConsumerStatefulWidget {
  const CalculatorsScreen({super.key});

  @override
  ConsumerState<CalculatorsScreen> createState() => _CalculatorsScreenState();
}

class _CalculatorsScreenState extends ConsumerState<CalculatorsScreen> {
  final List<Map<String, dynamic>> _calculators = [
    {
      'id': 'discount',
      'title': 'Discount',
      'icon': Icons.local_offer_rounded,
      'color': AppColors.catDiscount,
      'desc': 'Calculate final price',
    },
    {
      'id': 'tip',
      'title': 'Tip / Split',
      'icon': Icons.receipt_long_rounded,
      'color': AppColors.catTip,
      'desc': 'Restaurant bill splitter',
    },
    {
      'id': 'loan',
      'title': 'Loan / EMI',
      'icon': Icons.account_balance_rounded,
      'color': AppColors.catFinance,
      'desc': 'Monthly payment calc',
    },
    {
      'id': 'fuel',
      'title': 'Fuel Cost',
      'icon': Icons.local_gas_station_rounded,
      'color': AppColors.catFuel,
      'desc': 'Trip expense calculator',
    },
    {
      'id': 'percentage',
      'title': 'Percentage',
      'icon': Icons.percent_rounded,
      'color': AppColors.catMath,
      'desc': 'Changes & fractions',
    },
    {
      'id': 'base',
      'title': 'Number Base',
      'icon': Icons.data_object_rounded,
      'color': AppColors.catProgrammer,
      'desc': 'Hex, Bin, Oct, Dec',
    },
    {
      'id': 'speed',
      'title': 'Speed / Dist',
      'icon': Icons.speed_rounded,
      'color': AppColors.info,
      'desc': 'Time and travel calc',
    },
    {
      'id': 'bmi',
      'title': 'BMI',
      'icon': Icons.monitor_weight_rounded,
      'color': AppColors.catHealth,
      'desc': 'Body mass index',
    },
    {
      'id': 'date',
      'title': 'Date Diff',
      'icon': Icons.calendar_month_rounded,
      'color': AppColors.catDate,
      'desc': 'Days between dates',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final padding = ResponsiveHelper.screenPadding(context);

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(padding.left, 24, padding.right, 20),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Calculators',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Specialized tools for everyday tasks',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(padding.left, 0, padding.right, padding.bottom + 20),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 220,
                  childAspectRatio: 1.1,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final calc = _calculators[index];
                    return _CalcCard(
                      title: calc['title'],
                      desc: calc['desc'],
                      icon: calc['icon'],
                      color: calc['color'],
                      onTap: () => _openCalc(context, calc['id'], calc['title'], calc['color']),
                    ).animate().fadeIn(delay: (50 * index).ms).scale(curve: Curves.easeOutBack);
                  },
                  childCount: _calculators.length,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openCalc(BuildContext context, String id, String title, Color color) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => _CalcHostScreen(id: id, title: title, color: color),
      ),
    );
  }
}

class _CalcCard extends StatelessWidget {
  final String title;
  final String desc;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _CalcCard({
    required this.title,
    required this.desc,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 2,
      shadowColor: color.withValues(alpha: 0.2),
      child: InkWell(
        onTap: onTap,
        splashColor: color.withValues(alpha: 0.1),
        highlightColor: color.withValues(alpha: 0.05),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const Spacer(),
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                desc,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Host Screen ───────────────────────────────────────────────────────────────
class _CalcHostScreen extends ConsumerWidget {
  final String id;
  final String title;
  final Color color;

  const _CalcHostScreen({
    required this.id,
    required this.title,
    required this.color,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    Widget content;
    switch (id) {
      case 'discount':
        content = const _DiscountCalcTab();
        break;
      case 'tip':
        content = const _TipCalcTab();
        break;
      case 'loan':
        content = const _LoanCalcTab();
        break;
      case 'fuel':
        content = const _FuelCalcTab();
        break;
      case 'percentage':
        content = const _PercentageCalcTab();
        break;
      case 'base':
        content = const _NumberBaseCalcTab();
        break;
      case 'speed':
        content = const _SpeedCalcTab();
        break;
      case 'bmi':
        content = const _BmiCalcTab();
        break;
      case 'date':
        content = const _DateDiffCalcTab();
        break;
      default:
        content = const Center(child: Text('Not implemented yet.'));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      body: SafeArea(
        child: Theme(
          data: theme.copyWith(
            colorScheme: theme.colorScheme.copyWith(primary: color),
            primaryColor: color,
          ),
          child: content,
        ),
      ),
    );
  }
}

// ── Shared Shell ──────────────────────────────────────────────────────────────
class _FormCalcShell extends StatelessWidget {
  final List<Widget> fields;
  final VoidCallback onCalculate;
  final Widget? result;
  final Color? colorOverride;

  const _FormCalcShell({
    required this.fields,
    required this.onCalculate,
    this.result,
    this.colorOverride,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = colorOverride ?? theme.primaryColor;
    
    return SingleChildScrollView(
      padding: ResponsiveHelper.screenPadding(context).copyWith(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            elevation: 0,
            color: theme.colorScheme.surface,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (int i = 0; i < fields.length; i++) ...[
                    if (i > 0) const SizedBox(height: 16),
                    fields[i],
                  ],
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: onCalculate,
                    icon: const Icon(Icons.calculate_rounded),
                    label: const Text('Calculate'),
                    style: FilledButton.styleFrom(
                      backgroundColor: color,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ],
              ),
            ),
          ).animate().fadeIn().slideY(begin: 0.1),
          if (result != null)
            Padding(
              padding: const EdgeInsets.only(top: 24),
              child: result!.animate().scale(curve: Curves.easeOutBack),
            ),
        ],
      ),
    );
  }
}

Widget _resultBox(BuildContext context, Map<String, String> data, {Color? color}) {
  final theme = Theme.of(context);
  final c = color ?? theme.primaryColor;
  return Container(
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      gradient: LinearGradient(
        colors: [c, c.withValues(alpha: 0.8)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(20),
      boxShadow: [
        BoxShadow(
          color: c.withValues(alpha: 0.3),
          blurRadius: 12,
          offset: const Offset(0, 6),
        )
      ],
    ),
    child: Column(
      children: data.entries.map((e) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                e.key,
                style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.8)),
              ),
              Text(
                e.value,
                style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        );
      }).toList(),
    ),
  );
}

// ── Tip Calculator ────────────────────────────────────────────────────────────
class _TipCalcTab extends StatefulWidget { const _TipCalcTab(); @override State<_TipCalcTab> createState() => _TipCalcTabState(); }
class _TipCalcTabState extends State<_TipCalcTab> {
  final _bill = TextEditingController();
  final _tip = TextEditingController(text: '15');
  final _split = TextEditingController(text: '1');
  TipResult? _res;

  void _calc() {
    final b = double.tryParse(_bill.text) ?? 0;
    final t = double.tryParse(_tip.text) ?? 0;
    final s = int.tryParse(_split.text) ?? 1;
    setState(() => _res = TipCalculator.calculate(billAmount: b, tipPercent: t, splitCount: s));
  }

  @override
  Widget build(BuildContext context) {
    return _FormCalcShell(
      fields: [
        TextField(controller: _bill, decoration: const InputDecoration(labelText: 'Bill Amount', prefixIcon: Icon(Icons.receipt_long)), keyboardType: const TextInputType.numberWithOptions(decimal: true)),
        TextField(controller: _tip, decoration: const InputDecoration(labelText: 'Tip %', prefixIcon: Icon(Icons.percent)), keyboardType: const TextInputType.numberWithOptions(decimal: true)),
        TextField(controller: _split, decoration: const InputDecoration(labelText: 'Split Count', prefixIcon: Icon(Icons.group)), keyboardType: TextInputType.number),
      ],
      onCalculate: _calc,
      result: _res == null ? null : _resultBox(context, {
        'Tip Amount': fmtCurrency(_res!.tipAmount),
        'Total Bill': fmtCurrency(_res!.total),
        'Per Person': fmtCurrency(_res!.perPerson),
      }),
    );
  }
}

// ── Discount Calculator ───────────────────────────────────────────────────────
class _DiscountCalcTab extends StatefulWidget { const _DiscountCalcTab(); @override State<_DiscountCalcTab> createState() => _DiscountCalcTabState(); }
class _DiscountCalcTabState extends State<_DiscountCalcTab> {
  final _price = TextEditingController();
  final _disc = TextEditingController();
  final _tax = TextEditingController();
  DiscountResult? _res;

  void _calc() {
    final p = double.tryParse(_price.text) ?? 0;
    final d = double.tryParse(_disc.text) ?? 0;
    final t = double.tryParse(_tax.text) ?? 0;
    setState(() => _res = DiscountCalculator.calculate(originalPrice: p, discountPercent: d, taxPercent: t));
  }

  @override
  Widget build(BuildContext context) {
    return _FormCalcShell(
      fields: [
        TextField(controller: _price, decoration: const InputDecoration(labelText: 'Original Price', prefixIcon: Icon(Icons.price_change)), keyboardType: const TextInputType.numberWithOptions(decimal: true)),
        TextField(controller: _disc, decoration: const InputDecoration(labelText: 'Discount %', prefixIcon: Icon(Icons.percent)), keyboardType: const TextInputType.numberWithOptions(decimal: true)),
        TextField(controller: _tax, decoration: const InputDecoration(labelText: 'Tax % (Optional)', prefixIcon: Icon(Icons.account_balance_wallet)), keyboardType: const TextInputType.numberWithOptions(decimal: true)),
      ],
      onCalculate: _calc,
      result: _res == null ? null : _resultBox(context, {
        'Discount Amount': fmtCurrency(_res!.discountAmount),
        'Price after Disc': fmtCurrency(_res!.priceAfterDiscount),
        'Tax Amount': fmtCurrency(_res!.taxAmount),
        'Final Price': fmtCurrency(_res!.finalPrice),
        'Total Saved': fmtCurrency(_res!.totalSaved),
      }),
    );
  }
}

// ── Loan Calculator ───────────────────────────────────────────────────────────
class _LoanCalcTab extends StatefulWidget { const _LoanCalcTab(); @override State<_LoanCalcTab> createState() => _LoanCalcTabState(); }
class _LoanCalcTabState extends State<_LoanCalcTab> {
  final _prin = TextEditingController();
  final _rate = TextEditingController();
  final _months = TextEditingController();
  LoanResult? _res;

  void _calc() {
    final p = double.tryParse(_prin.text) ?? 0;
    final r = double.tryParse(_rate.text) ?? 0;
    final m = int.tryParse(_months.text) ?? 0;
    setState(() => _res = LoanCalculator.calculate(principal: p, annualRate: r, tenureMonths: m));
  }

  @override
  Widget build(BuildContext context) {
    return _FormCalcShell(
      fields: [
        TextField(controller: _prin, decoration: const InputDecoration(labelText: 'Principal Amount', prefixIcon: Icon(Icons.monetization_on)), keyboardType: const TextInputType.numberWithOptions(decimal: true)),
        TextField(controller: _rate, decoration: const InputDecoration(labelText: 'Annual Interest Rate %', prefixIcon: Icon(Icons.percent)), keyboardType: const TextInputType.numberWithOptions(decimal: true)),
        TextField(controller: _months, decoration: const InputDecoration(labelText: 'Tenure (Months)', prefixIcon: Icon(Icons.calendar_today)), keyboardType: TextInputType.number),
      ],
      onCalculate: _calc,
      result: _res == null ? null : _resultBox(context, {
        'Monthly EMI': fmtCurrency(_res!.emi),
        'Total Interest': fmtCurrency(_res!.totalInterest),
        'Total Payment': fmtCurrency(_res!.totalPayment),
      }),
    );
  }
}

// ── Fuel Calculator ───────────────────────────────────────────────────────────
class _FuelCalcTab extends StatefulWidget { const _FuelCalcTab(); @override State<_FuelCalcTab> createState() => _FuelCalcTabState(); }
class _FuelCalcTabState extends State<_FuelCalcTab> {
  final _dist = TextEditingController();
  final _eff = TextEditingController();
  final _price = TextEditingController();
  FuelResult? _res;

  void _calc() {
    final d = double.tryParse(_dist.text) ?? 0;
    final e = double.tryParse(_eff.text) ?? 0;
    final p = double.tryParse(_price.text) ?? 0;
    setState(() => _res = FuelCalculator.calculate(distance: d, fuelEfficiency: e, fuelPrice: p));
  }

  @override
  Widget build(BuildContext context) {
    return _FormCalcShell(
      fields: [
        TextField(controller: _dist, decoration: const InputDecoration(labelText: 'Distance', prefixIcon: Icon(Icons.route)), keyboardType: const TextInputType.numberWithOptions(decimal: true)),
        TextField(controller: _eff, decoration: const InputDecoration(labelText: 'Fuel Efficiency (e.g. km/L)', prefixIcon: Icon(Icons.speed)), keyboardType: const TextInputType.numberWithOptions(decimal: true)),
        TextField(controller: _price, decoration: const InputDecoration(labelText: 'Fuel Price (per L/gal)', prefixIcon: Icon(Icons.local_gas_station)), keyboardType: const TextInputType.numberWithOptions(decimal: true)),
      ],
      onCalculate: _calc,
      result: _res == null ? null : _resultBox(context, {
        'Fuel Needed': '${fmtNum(_res!.fuelNeeded)} units',
        'Total Cost': fmtCurrency(_res!.totalCost),
        'Cost / Distance': fmtCurrency(_res!.costPerKm),
      }),
    );
  }
}

// ── Percentage Calculator ─────────────────────────────────────────────────────
class _PercentageCalcTab extends StatefulWidget { const _PercentageCalcTab(); @override State<_PercentageCalcTab> createState() => _PercentageCalcTabState(); }
class _PercentageCalcTabState extends State<_PercentageCalcTab> {
  final _pc1 = TextEditingController(); final _v1 = TextEditingController();
  final _v2 = TextEditingController(); final _v3 = TextEditingController();
  final _v4 = TextEditingController(); final _v5 = TextEditingController();
  
  String? _r1, _r2, _r3;

  void _calc() {
    setState(() {
      final p1 = double.tryParse(_pc1.text); final val1 = double.tryParse(_v1.text);
      if (p1 != null && val1 != null) _r1 = fmtNum(PercentageCalculator.percentOf(p1, val1));
      
      final val2 = double.tryParse(_v2.text); final val3 = double.tryParse(_v3.text);
      if (val2 != null && val3 != null) _r2 = '${fmtNum(PercentageCalculator.whatPercent(val2, val3))}%';
      
      final val4 = double.tryParse(_v4.text); final val5 = double.tryParse(_v5.text);
      if (val4 != null && val5 != null) _r3 = '${fmtNum(PercentageCalculator.percentChange(val4, val5))}%';
    });
  }

  @override
  Widget build(BuildContext context) {
    return _FormCalcShell(
      fields: [
        Text('What is X% of Y?', style: Theme.of(context).textTheme.titleSmall),
        Row(children: [
          Expanded(child: TextField(controller: _pc1, decoration: const InputDecoration(labelText: 'X %'))), const SizedBox(width: 8),
          Expanded(child: TextField(controller: _v1, decoration: const InputDecoration(labelText: 'Y'))),
        ]),
        if (_r1 != null) Text('Result: $_r1', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.catMath)),
        const Divider(height: 32),
        
        Text('X is what % of Y?', style: Theme.of(context).textTheme.titleSmall),
        Row(children: [
          Expanded(child: TextField(controller: _v2, decoration: const InputDecoration(labelText: 'X'))), const SizedBox(width: 8),
          Expanded(child: TextField(controller: _v3, decoration: const InputDecoration(labelText: 'Y'))),
        ]),
        if (_r2 != null) Text('Result: $_r2', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.catMath)),
        const Divider(height: 32),
        
        Text('% Change from X to Y', style: Theme.of(context).textTheme.titleSmall),
        Row(children: [
          Expanded(child: TextField(controller: _v4, decoration: const InputDecoration(labelText: 'Old X'))), const SizedBox(width: 8),
          Expanded(child: TextField(controller: _v5, decoration: const InputDecoration(labelText: 'New Y'))),
        ]),
        if (_r3 != null) Text('Result: $_r3', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.catMath)),
      ],
      onCalculate: _calc,
    );
  }
}

// ── Base Converter ────────────────────────────────────────────────────────────
class _NumberBaseCalcTab extends StatefulWidget { const _NumberBaseCalcTab(); @override State<_NumberBaseCalcTab> createState() => _NumberBaseCalcTabState(); }
class _NumberBaseCalcTabState extends State<_NumberBaseCalcTab> {
  final _val = TextEditingController();
  int _base = 10;
  Map<String, String>? _res;

  void _calc() {
    try {
      final dec = int.parse(_val.text.trim(), radix: _base);
      setState(() => _res = NumberBaseConverter.allRepresentations(dec));
    } catch (_) {
      setState(() => _res = {'Error': 'Invalid input for base $_base'});
    }
  }

  @override
  Widget build(BuildContext context) {
    return _FormCalcShell(
      fields: [
        DropdownButtonFormField<int>(
          value: _base,
          items: NumberBaseConverter.bases.entries.map((e) => DropdownMenuItem(value: e.value, child: Text(e.key))).toList(),
          onChanged: (v) => setState(() => _base = v!),
          decoration: const InputDecoration(labelText: 'Input Base'),
        ),
        TextField(controller: _val, decoration: const InputDecoration(labelText: 'Value', prefixIcon: Icon(Icons.numbers))),
      ],
      onCalculate: _calc,
      result: _res == null ? null : _resultBox(context, _res!),
    );
  }
}

// ── Speed Dist Time ───────────────────────────────────────────────────────────
class _SpeedCalcTab extends StatefulWidget { const _SpeedCalcTab(); @override State<_SpeedCalcTab> createState() => _SpeedCalcTabState(); }
class _SpeedCalcTabState extends State<_SpeedCalcTab> {
  final _s = TextEditingController();
  final _d = TextEditingController();
  final _t = TextEditingController();
  SpeedDistTimeResult? _res;

  void _calc() {
    final s = double.tryParse(_s.text);
    final d = double.tryParse(_d.text);
    final t = double.tryParse(_t.text);
    setState(() => _res = SpeedDistanceTimeCalculator.calculate(speed: s, distance: d, timeHours: t));
  }

  @override
  Widget build(BuildContext context) {
    return _FormCalcShell(
      fields: [
        const Text('Enter any TWO values to find the third:'),
        TextField(controller: _s, decoration: const InputDecoration(labelText: 'Speed (km/h)', prefixIcon: Icon(Icons.speed))),
        TextField(controller: _d, decoration: const InputDecoration(labelText: 'Distance (km)', prefixIcon: Icon(Icons.route))),
        TextField(controller: _t, decoration: const InputDecoration(labelText: 'Time (hours)', prefixIcon: Icon(Icons.timer))),
      ],
      onCalculate: _calc,
      result: _res == null ? null : _resultBox(context, {
        'Speed': '${fmtNum(_res!.speed)} km/h',
        'Distance': '${fmtNum(_res!.distance)} km',
        'Time': _res!.timeFormatted,
      }),
    );
  }
}

// ── BMI Calculator ────────────────────────────────────────────────────────────
class _BmiCalcTab extends StatefulWidget { const _BmiCalcTab(); @override State<_BmiCalcTab> createState() => _BmiCalcTabState(); }
class _BmiCalcTabState extends State<_BmiCalcTab> {
  final _w = TextEditingController();
  final _h = TextEditingController();
  BmiResult? _res;

  void _calc() {
    final w = double.tryParse(_w.text) ?? 0;
    final h = double.tryParse(_h.text) ?? 0;
    setState(() => _res = BmiCalculator.calculate(weightKg: w, heightCm: h));
  }

  @override
  Widget build(BuildContext context) {
    return _FormCalcShell(
      fields: [
        TextField(controller: _w, decoration: const InputDecoration(labelText: 'Weight (kg)', prefixIcon: Icon(Icons.monitor_weight))),
        TextField(controller: _h, decoration: const InputDecoration(labelText: 'Height (cm)', prefixIcon: Icon(Icons.height))),
      ],
      onCalculate: _calc,
      result: _res == null ? null : _resultBox(context, {
        'BMI': _res!.bmi.toStringAsFixed(2),
        'Category': _res!.category,
      }),
    );
  }
}

// ── Date Difference ───────────────────────────────────────────────────────────
class _DateDiffCalcTab extends StatefulWidget { const _DateDiffCalcTab(); @override State<_DateDiffCalcTab> createState() => _DateDiffCalcTabState(); }
class _DateDiffCalcTabState extends State<_DateDiffCalcTab> {
  DateTime? _from;
  DateTime? _to;
  DateDiffResult? _res;

  Future<void> _pickFrom() async {
    final d = await showDatePicker(context: context, initialDate: DateTime.now(), firstDate: DateTime(1900), lastDate: DateTime(2100));
    if (d != null) setState(() => _from = d);
  }

  Future<void> _pickTo() async {
    final d = await showDatePicker(context: context, initialDate: DateTime.now(), firstDate: DateTime(1900), lastDate: DateTime(2100));
    if (d != null) setState(() => _to = d);
  }

  void _calc() {
    if (_from != null && _to != null) {
      setState(() => _res = DateDiffCalculator.calculate(_from!, _to!));
    }
  }

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('d MMMM yyyy');
    return _FormCalcShell(
      fields: [
        GestureDetector(
          onTap: _pickFrom,
          child: InputDecorator(
            decoration: const InputDecoration(labelText: 'From Date', prefixIcon: Icon(Icons.calendar_today)),
            child: Text(_from == null ? 'Tap to select' : fmt.format(_from!)),
          ),
        ),
        GestureDetector(
          onTap: _pickTo,
          child: InputDecorator(
            decoration: const InputDecoration(labelText: 'To Date', prefixIcon: Icon(Icons.event)),
            child: Text(_to == null ? 'Tap to select' : fmt.format(_to!)),
          ),
        ),
      ],
      onCalculate: _calc,
      result: _res == null ? null : _resultBox(context, {
        'Difference': '${_res!.years}y ${_res!.months}m ${_res!.days}d',
        'Total Days': '${_res!.totalDays}',
        'Total Weeks': '${_res!.totalWeeks}',
      }),
    );
  }
}
