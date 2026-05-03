# ✨ Magic Calc

> **"Type Anything, Get the Answer"**
> 
> An intelligent offline calculator + converter with Magic Mode, full history, and a premium responsive UI — built with Flutter for Android, Web, and Windows from a single codebase.

---

## 📦 Project Structure

```
magic_calc/
├── lib/
│   ├── main.dart                          # App entry point + Hive init
│   ├── app.dart                           # MaterialApp, theme, routing
│   ├── core/
│   │   ├── constants/app_colors.dart      # Brand color palette
│   │   └── utils/responsive_helper.dart  # Breakpoints & layout utils
│   ├── data/
│   │   ├── models/calculation_record.dart # Core data model
│   │   └── repositories/history_repository.dart  # Hive CRUD
│   ├── domain/
│   │   ├── engines/
│   │   │   ├── magic_engine.dart          # 🧠 Intent parser & router
│   │   │   ├── calculators.dart           # Math, Age, BMI, Interest, DateDiff
│   │   │   └── unit_converter.dart        # 200+ offline unit conversions
│   │   └── providers/app_providers.dart   # All Riverpod providers
│   └── presentation/
│       ├── screens/
│       │   ├── home_screen.dart           # Root screen wiring
│       │   ├── magic_screen.dart          # ⭐ Magic Mode UI
│       │   ├── history_screen.dart        # History list, search, filter
│       │   ├── converter_screen.dart      # Universal unit converter UI
│       │   └── calculators_screen.dart    # Tabbed calculator suite
│       └── widgets/
│           ├── adaptive_scaffold.dart     # Mobile bottom nav / Desktop sidebar
│           ├── magic_result_card.dart     # Animated result + editable field
│           └── history_tile_widget.dart   # Swipeable history tile
├── android/                               # Android platform files
├── web/                                   # Web platform files
├── windows/                               # Windows platform files
├── pubspec.yaml
└── README.md
```

---

## 🚀 Quick Start (Copy-Paste-Run)

### Prerequisites

```bash
# 1. Install Flutter (if not installed)
# https://docs.flutter.dev/get-started/install

# 2. Verify installation
flutter doctor

# 3. Check Flutter version (requires 3.x+)
flutter --version
```

### Step 1 — Get dependencies

```bash
cd magic_calc
flutter pub get
```

### Step 2 — Run on your platform

```bash
# Android (connect a device or start emulator first)
flutter run

# Android (specific device)
flutter run -d <device-id>

# Web (browser)
flutter run -d chrome

# Windows Desktop
flutter run -d windows
```

---

## 📱 Build for Release

### Android APK
```bash
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk
```

### Android App Bundle (Play Store)
```bash
flutter build appbundle --release
# Output: build/app/outputs/bundle/release/app-release.aab
```

### Web
```bash
flutter build web --release
# Output: build/web/
# Deploy the build/web/ folder to any static host (Netlify, Vercel, Firebase, etc.)
```

### Windows
```bash
flutter build windows --release
# Output: build/windows/x64/runner/Release/
```

---

## ✨ Features

### 🧠 Magic Mode
Type **anything** in natural language:

| You type | Magic Calc does |
|---|---|
| `2 + 3 * 4` | Math expression evaluation |
| `10 km to meter` | Unit conversion |
| `age from 1 jan 1995` | Age calculation |
| `simple interest 50000 8% 3 years` | SI calculation |
| `compound interest 100000 6% 5 years` | CI with monthly compounding |
| `bmi 70kg 175cm` | BMI + category |
| `sqrt(144)` | Scientific function |
| `100 celsius to fahrenheit` | Temperature conversion |
| `days from 1/1/2020 to today` | Date difference |

### ✏️ Editable Results
- Every result is **editable** in-place
- Shows **System Result** vs **User Modified** result side-by-side
- Modified entries are visually highlighted with a pink badge
- Undo edit with one tap

### 💾 Offline History (Hive)
- All calculations saved **locally on device**
- Works **100% offline** — no internet, no cloud
- Search history by input, formula, or result
- Filter to show **modified-only** entries
- Swipe-to-delete individual entries
- Delete all with confirmation dialog
- **Tap any history item** to reload it in Magic Mode

### 🌍 Universal Unit Converter (200+ units)
| Category | Examples |
|---|---|
| Length | mm, cm, m, km, inch, foot, mile, light-year |
| Weight | mg, g, kg, ton, oz, lb, stone |
| Temperature | Celsius, Fahrenheit, Kelvin |
| Speed | m/s, km/h, mph, knot, ft/s |
| Time | ms, second, minute, hour, day, week, month, year |
| Area | mm², cm², m², km², ft², acre, hectare |
| Volume | ml, l, m³, gallon, quart, pint, cup |
| Storage | bit, byte, KB, MB, GB, TB, PB |
| Energy | J, kJ, cal, kcal, Wh, kWh, BTU |
| Pressure | Pa, kPa, bar, PSI, atm, mmHg |

### 🧮 Core Calculators
- **Basic Calculator** — standard 4-function with percentage
- **Scientific Calculator** — sin, cos, tan, log, ln, sqrt, power, constants (π, e)
- **Age Calculator** — exact years/months/days with date picker
- **Interest Calculator** — Simple Interest & Compound Interest (monthly)
- **BMI Calculator** — with visual scale and category
- **Date Difference** — between any two dates

### 🎨 Premium UI/UX
- Dark & Light mode toggle
- **Responsive layout**: sidebar on tablet/desktop, bottom nav on mobile
- Animated transitions with `flutter_animate`
- Gradient Magic Mode input with glow effect
- Card-based, clean design
- Quick-example chips for discovery

---

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────┐
│               Presentation Layer                │
│   Screens + Widgets (StatelessWidget / Consumer) │
└──────────────────────┬──────────────────────────┘
                       │ watch / read
┌──────────────────────▼──────────────────────────┐
│               Domain Layer                      │
│   Riverpod Providers + Notifiers                │
│   MagicEngine · Calculators · UnitConverter     │
└──────────────────────┬──────────────────────────┘
                       │ CRUD
┌──────────────────────▼──────────────────────────┐
│               Data Layer                        │
│   HistoryRepository → Hive Box (offline)        │
│   CalculationRecord (model)                     │
└─────────────────────────────────────────────────┘
```

**State management:** Riverpod (`flutter_riverpod`)  
**Local storage:** Hive (`hive_flutter`) — no internet required  
**Fonts:** Google Fonts / Poppins  
**Animations:** flutter_animate  

---

## 🔧 Troubleshooting

### `flutter pub get` fails
```bash
flutter clean
flutter pub cache repair
flutter pub get
```

### Windows build fails
```bash
# Enable Windows desktop support first
flutter config --enable-windows-desktop
flutter pub get
flutter build windows
```

### Web build fails
```bash
# Enable web support first
flutter config --enable-web
flutter pub get
flutter build web
```

### Hive error on fresh run
```bash
flutter clean
flutter pub get
flutter run
```

---

## 📋 Dependencies

| Package | Version | Purpose |
|---|---|---|
| flutter_riverpod | ^2.4.9 | State management |
| hive_flutter | ^1.1.0 | Offline local storage |
| intl | ^0.19.0 | Date/number formatting |
| google_fonts | ^6.1.0 | Poppins font |
| flutter_animate | ^4.3.0 | Smooth animations |
| uuid | ^4.3.3 | Unique record IDs |

---

## 📄 License

MIT — free to use, modify, and distribute.

---

*Built with ❤️ using Flutter — one codebase, every platform.*
