import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'core/storage/local_storage.dart';

import 'features/home/screens/home_screen.dart';
import 'features/predictions/screens/predictions_screen.dart';
import 'features/top_picks/screens/top_picks_screen.dart';
import 'features/correct_score/screens/correct_score_screen.dart';
import 'features/anytime_scorer/screens/anytime_scorer_screen.dart';
import 'features/market_picks/screens/market_picks_screen.dart';
import 'features/combo/screens/combo_screen.dart';
import 'features/won_slips/screens/won_slips_screen.dart';

// ── Theme scope — exposes toggle to the whole widget tree ─────────────────────

class ThemeScope extends InheritedWidget {
  final bool isDark;
  final VoidCallback toggle;

  const ThemeScope({
    super.key,
    required this.isDark,
    required this.toggle,
    required super.child,
  });

  static ThemeScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ThemeScope>();
    assert(scope != null, 'No ThemeScope found in context');
    return scope!;
  }

  @override
  bool updateShouldNotify(ThemeScope old) => isDark != old.isDark;
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final isDark = await LocalStorage.isDarkMode();
  runApp(IXTipsApp(initialDark: isDark));
}

class IXTipsApp extends StatefulWidget {
  final bool initialDark;
  const IXTipsApp({super.key, required this.initialDark});

  @override
  State<IXTipsApp> createState() => _IXTipsAppState();
}

class _IXTipsAppState extends State<IXTipsApp> {
  late bool _isDark;

  @override
  void initState() {
    super.initState();
    _isDark = widget.initialDark;
  }

  void _toggleTheme() {
    setState(() => _isDark = !_isDark);
    LocalStorage.setDarkMode(_isDark);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'IX-Tips',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: _isDark ? ThemeMode.dark : ThemeMode.light,
      builder: (context, child) => ThemeScope(
        isDark: _isDark,
        toggle: _toggleTheme,
        child: child!,
      ),
      initialRoute: '/',
      routes: {
        '/': (_) => const _Shell(),
      },
      onGenerateRoute: (settings) {
        Widget page;
        switch (settings.name) {
          case '/predictions':
            page = const PredictionsScreen();
          case '/top-picks':
            page = const TopPicksScreen();
          case '/correct-score':
            page = const CorrectScoreScreen();
          case '/anytime-scorer':
            page = const AnytimeScorerScreen();
          case '/market-picks':
            page = const MarketPicksScreen();
          case '/combo':
            page = const ComboScreen();
          case '/won-slips':
            page = const WonSlipsScreen();
          default:
            return null;
        }
        return MaterialPageRoute(builder: (_) => page);
      },
    );
  }
}

// ── Bottom-nav shell ──────────────────────────────────────────────────────────

class _Shell extends StatefulWidget {
  const _Shell();

  @override
  State<_Shell> createState() => _ShellState();
}

class _ShellState extends State<_Shell> {
  int _index = 0;

  static const List<NavigationDestination> _items = [
    NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
    NavigationDestination(icon: Icon(Icons.sports_soccer_outlined), selectedIcon: Icon(Icons.sports_soccer), label: 'Predictions'),
    NavigationDestination(icon: Icon(Icons.star_outline), selectedIcon: Icon(Icons.star), label: 'Top Picks'),
    NavigationDestination(icon: Icon(Icons.my_location_outlined), selectedIcon: Icon(Icons.my_location), label: 'Score'),
    NavigationDestination(icon: Icon(Icons.trending_up), label: 'Markets'),
    NavigationDestination(icon: Icon(Icons.emoji_events_outlined), selectedIcon: Icon(Icons.emoji_events), label: 'Won'),
  ];

  Widget _buildScreen(int index) {
    switch (index) {
      case 0: return const HomeScreen();
      case 1: return const PredictionsScreen();
      case 2: return const TopPicksScreen();
      case 3: return const CorrectScoreScreen();
      case 4: return const MarketPicksScreen();
      case 5: return const WonSlipsScreen();
      default: return const HomeScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: KeyedSubtree(
        key: ValueKey(_index),
        child: _buildScreen(_index),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: _items,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
    );
  }
}
