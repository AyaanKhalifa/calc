import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../widgets/adaptive_scaffold.dart';
import 'calculators_screen.dart';
import 'converter_screen.dart';
import 'history_screen.dart';
import 'magic_screen.dart';
import 'standard_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AdaptiveScaffold(
      pages: const [
        StandardScreen(),
        MagicScreen(),
        HistoryScreen(),
        ConverterScreen(),
        CalculatorsScreen(),
      ],
    );
  }
}
