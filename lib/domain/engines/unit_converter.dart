import 'dart:math';

class UnitConverter {
  UnitConverter._();

  /// Convert [value] from [from] unit to [to] unit.
  static double? convert(double value, String from, String to) {
    final f = _normalize(from);
    final t = _normalize(to);
    if (f == t) return value;

    // Try each category
    return _convertLength(value, f, t) ??
        _convertWeight(value, f, t) ??
        _convertTemperature(value, f, t) ??
        _convertSpeed(value, f, t) ??
        _convertTime(value, f, t) ??
        _convertArea(value, f, t) ??
        _convertVolume(value, f, t) ??
        _convertStorage(value, f, t) ??
        _convertEnergy(value, f, t) ??
        _convertPressure(value, f, t);
  }

  static String _normalize(String unit) => unit
      .trim()
      .toLowerCase()
      .replaceAll('²', '2')
      .replaceAll('³', '3');

  // ── LENGTH (base: meter) ──────────────────────────────────────────────────
  static const _length = {
    'mm': 0.001,
    'cm': 0.01,
    'm': 1.0,
    'km': 1000.0,
    'in': 0.0254,
    'ft': 0.3048,
    'yd': 0.9144,
    'mi': 1609.344,
    'nm': 1852.0,
    'ly': 9.461e15,
  };

  static double? _convertLength(double v, String f, String t) {
    final ff = _length[f];
    final ft = _length[t];
    if (ff == null || ft == null) return null;
    return v * ff / ft;
  }

  // ── WEIGHT (base: kilogram) ───────────────────────────────────────────────
  static const _weight = {
    'mg': 0.000001,
    'g': 0.001,
    'kg': 1.0,
    'ton': 1000.0,
    'oz': 0.0283495,
    'lb': 0.453592,
    'st': 6.35029,
  };

  static double? _convertWeight(double v, String f, String t) {
    final ff = _weight[f];
    final ft = _weight[t];
    if (ff == null || ft == null) return null;
    return v * ff / ft;
  }

  // ── TEMPERATURE (special) ─────────────────────────────────────────────────
  static double? _convertTemperature(double v, String f, String t) {
    final tempUnits = {'c', 'f', 'k'};
    if (!tempUnits.contains(f) || !tempUnits.contains(t)) return null;

    double celsius;
    if (f == 'c') {
      celsius = v;
    } else if (f == 'f') {
      celsius = (v - 32) * 5 / 9;
    } else {
      celsius = v - 273.15;
    }

    if (t == 'c') return celsius;
    if (t == 'f') return celsius * 9 / 5 + 32;
    return celsius + 273.15;
  }

  // ── SPEED (base: m/s) ─────────────────────────────────────────────────────
  static const _speed = {
    'm/s': 1.0,
    'km/h': 1 / 3.6,
    'mph': 0.44704,
    'knot': 0.514444,
    'ft/s': 0.3048,
  };

  static double? _convertSpeed(double v, String f, String t) {
    final ff = _speed[f];
    final ft = _speed[t];
    if (ff == null || ft == null) return null;
    return v * ff / ft;
  }

  // ── TIME (base: second) ───────────────────────────────────────────────────
  static const _time = {
    'ms': 0.001,
    's': 1.0,
    'min': 60.0,
    'h': 3600.0,
    'day': 86400.0,
    'week': 604800.0,
    'month': 2629800.0,
    'year': 31557600.0,
  };

  static double? _convertTime(double v, String f, String t) {
    final ff = _time[f];
    final ft = _time[t];
    if (ff == null || ft == null) return null;
    return v * ff / ft;
  }

  // ── AREA (base: m²) ───────────────────────────────────────────────────────
  static const _area = {
    'mm2': 0.000001,
    'cm2': 0.0001,
    'm2': 1.0,
    'km2': 1e6,
    'in2': 0.00064516,
    'ft2': 0.092903,
    'yd2': 0.836127,
    'mi2': 2589988.0,
    'acre': 4046.86,
    'ha': 10000.0,
  };

  static double? _convertArea(double v, String f, String t) {
    final ff = _area[f];
    final ft = _area[t];
    if (ff == null || ft == null) return null;
    return v * ff / ft;
  }

  // ── VOLUME (base: liter) ──────────────────────────────────────────────────
  static const _volume = {
    'ml': 0.001,
    'l': 1.0,
    'm3': 1000.0,
    'cm3': 0.001,
    'gal': 3.78541,
    'qt': 0.946353,
    'pt': 0.473176,
    'cup': 0.236588,
    'floz': 0.0295735,
    'tbsp': 0.0147868,
    'tsp': 0.00492892,
  };

  static double? _convertVolume(double v, String f, String t) {
    final ff = _volume[f];
    final ft = _volume[t];
    if (ff == null || ft == null) return null;
    return v * ff / ft;
  }

  // ── STORAGE (base: byte) ──────────────────────────────────────────────────
  static const _storage = {
    'bit': 0.125,
    'b': 1.0,
    'kb': 1024.0,
    'mb': 1048576.0,
    'gb': 1073741824.0,
    'tb': 1099511627776.0,
    'pb': 1.126e15,
  };

  static double? _convertStorage(double v, String f, String t) {
    final ff = _storage[f];
    final ft = _storage[t];
    if (ff == null || ft == null) return null;
    return v * ff / ft;
  }

  // ── ENERGY (base: joule) ──────────────────────────────────────────────────
  static const _energy = {
    'j': 1.0,
    'kj': 1000.0,
    'cal': 4.184,
    'kcal': 4184.0,
    'wh': 3600.0,
    'kwh': 3600000.0,
    'ev': 1.602e-19,
    'btu': 1055.06,
  };

  static double? _convertEnergy(double v, String f, String t) {
    final ff = _energy[f];
    final ft = _energy[t];
    if (ff == null || ft == null) return null;
    return v * ff / ft;
  }

  // ── PRESSURE (base: pascal) ───────────────────────────────────────────────
  static const _pressure = {
    'pa': 1.0,
    'kpa': 1000.0,
    'mpa': 1e6,
    'bar': 100000.0,
    'mbar': 100.0,
    'psi': 6894.76,
    'atm': 101325.0,
    'torr': 133.322,
  };

  static double? _convertPressure(double v, String f, String t) {
    final ff = _pressure[f];
    final ft = _pressure[t];
    if (ff == null || ft == null) return null;
    return v * ff / ft;
  }

  static String format(double value) {
    if (value.abs() >= 1e15 || (value.abs() < 1e-4 && value != 0)) {
      return value.toStringAsExponential(4);
    }
    final str = value.toStringAsFixed(6);
    return str.contains('.') ? str.replaceAll(RegExp(r'\.?0+$'), '') : str;
  }

  static String? getCategory(String unit) {
    final u = _normalize(unit);
    if (_length.containsKey(u)) return 'Length';
    if (_weight.containsKey(u)) return 'Weight';
    if ({'c', 'f', 'k'}.contains(u)) return 'Temperature';
    if (_speed.containsKey(u)) return 'Speed';
    if (_time.containsKey(u)) return 'Time';
    if (_area.containsKey(u)) return 'Area';
    if (_volume.containsKey(u)) return 'Volume';
    if (_storage.containsKey(u)) return 'Storage';
    if (_energy.containsKey(u)) return 'Energy';
    if (_pressure.containsKey(u)) return 'Pressure';
    return null;
  }

  /// All categories with display names mapped to internal unit codes
  static Map<String, Map<String, String>> get allCategories => {
        'Length': {
          'Millimeter (mm)': 'mm',
          'Centimeter (cm)': 'cm',
          'Meter (m)': 'm',
          'Kilometer (km)': 'km',
          'Inch (in)': 'in',
          'Foot (ft)': 'ft',
          'Yard (yd)': 'yd',
          'Mile (mi)': 'mi',
          'Nautical Mile (nm)': 'nm',
        },
        'Weight': {
          'Milligram (mg)': 'mg',
          'Gram (g)': 'g',
          'Kilogram (kg)': 'kg',
          'Ton (t)': 'ton',
          'Ounce (oz)': 'oz',
          'Pound (lb)': 'lb',
          'Stone (st)': 'st',
        },
        'Volume': {
          'Milliliter (mL)': 'ml',
          'Liter (L)': 'l',
          'Cubic Meter (m³)': 'm3',
          'Cubic Centimeter (cm³)': 'cm3',
          'Gallon (US)': 'gal',
          'Quart (qt)': 'qt',
          'Pint (pt)': 'pt',
          'Cup (US)': 'cup',
          'Fluid Ounce (fl oz)': 'floz',
          'Tablespoon (tbsp)': 'tbsp',
          'Teaspoon (tsp)': 'tsp',
        },
        'Temperature': {
          'Celsius (°C)': 'c',
          'Fahrenheit (°F)': 'f',
          'Kelvin (K)': 'k',
        },
        'Speed': {
          'Meters/Second (m/s)': 'm/s',
          'Kilometers/Hour (km/h)': 'km/h',
          'Miles/Hour (mph)': 'mph',
          'Knot': 'knot',
          'Feet/Second (ft/s)': 'ft/s',
        },
        'Time': {
          'Millisecond (ms)': 'ms',
          'Second (s)': 's',
          'Minute (min)': 'min',
          'Hour (h)': 'h',
          'Day': 'day',
          'Week': 'week',
          'Month': 'month',
          'Year': 'year',
        },
        'Area': {
          'Sq Millimeter (mm²)': 'mm2',
          'Sq Centimeter (cm²)': 'cm2',
          'Sq Meter (m²)': 'm2',
          'Sq Kilometer (km²)': 'km2',
          'Sq Inch (in²)': 'in2',
          'Sq Foot (ft²)': 'ft2',
          'Sq Yard (yd²)': 'yd2',
          'Sq Mile (mi²)': 'mi2',
          'Acre': 'acre',
          'Hectare (ha)': 'ha',
        },
        'Storage': {
          'Bit': 'bit',
          'Byte (B)': 'b',
          'Kilobyte (KB)': 'kb',
          'Megabyte (MB)': 'mb',
          'Gigabyte (GB)': 'gb',
          'Terabyte (TB)': 'tb',
          'Petabyte (PB)': 'pb',
        },
        'Energy': {
          'Joule (J)': 'j',
          'Kilojoule (kJ)': 'kj',
          'Calorie (cal)': 'cal',
          'Kilocalorie (kcal)': 'kcal',
          'Watt-hour (Wh)': 'wh',
          'Kilowatt-hour (kWh)': 'kwh',
          'Electronvolt (eV)': 'ev',
          'BTU': 'btu',
        },
        'Pressure': {
          'Pascal (Pa)': 'pa',
          'Kilopascal (kPa)': 'kpa',
          'Megapascal (MPa)': 'mpa',
          'Bar': 'bar',
          'Millibar (mbar)': 'mbar',
          'PSI': 'psi',
          'Atmosphere (atm)': 'atm',
          'Torr': 'torr',
        },
      };
}
