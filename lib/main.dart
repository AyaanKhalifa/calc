import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app.dart';
import 'domain/engines/currency_converter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive for offline-first local storage
  await Hive.initFlutter();

  // Open boxes
  await Hive.openBox<Map>('calculations');
  await Hive.openBox('settings');

  // Fetch real-time currency rates in the background
  CurrencyConverter.fetchRates();

  runApp(
    const ProviderScope(
      child: MagicCalcApp(),
    ),
  );
}
