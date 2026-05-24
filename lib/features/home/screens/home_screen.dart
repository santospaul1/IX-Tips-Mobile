import 'package:flutter/material.dart';
import '../../predictions/services/predictions_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../main.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _service = PredictionsService();
  Map<String, dynamic>? _summary;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await _service.fetchSummary();
      setState(() {
        _summary = data;
        _loading = false;
      });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.sports_soccer, color: AppColors.blue),
            const SizedBox(width: 8),
            const Text('IX-Tips', style: TextStyle(fontWeight: FontWeight.w800)),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(
              ThemeScope.of(context).isDark ? Icons.light_mode : Icons.dark_mode,
            ),
            onPressed: () => ThemeScope.of(context).toggle(),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _buildHeader(),
                  const SizedBox(height: 16),
                  if (_summary != null) _buildStatsGrid(),
                  const SizedBox(height: 24),
                  _buildQuickNav(context),
                ],
              ),
            ),
    );
  }

  Widget _buildHeader() {
    final date = _summary?['date'] ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Today\'s Predictions',
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontSize: 22)),
        const SizedBox(height: 4),
        Text(date,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(fontSize: 13)),
      ],
    );
  }

  Widget _buildStatsGrid() {
    final s = _summary!;
    final items = [
      _StatItem('Predictions', '${s['predictions'] ?? 0}', Icons.sports_soccer, AppColors.blue),
      _StatItem('Top Picks', '${s['top_picks'] ?? 0}', Icons.star, AppColors.amber),
      _StatItem('Won Today', '${s['won_today'] ?? 0}', Icons.check_circle, AppColors.green),
      _StatItem(
        'Accuracy',
        s['accuracy_today'] != null ? '${s['accuracy_today']}%' : '-',
        Icons.trending_up,
        AppColors.green,
      ),
    ];

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.8,
      children: items.map(_buildStatCard).toList(),
    );
  }

  Widget _buildStatCard(_StatItem item) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(item.icon, size: 18, color: item.color),
                const SizedBox(width: 6),
                Flexible(
                    child: Text(item.label,
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                        overflow: TextOverflow.ellipsis)),
              ],
            ),
            Text(item.value,
                style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: item.color)),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickNav(BuildContext context) {
    final items = [
      _NavItem('Predictions', Icons.sports_soccer, '/predictions'),
      _NavItem('Top Picks', Icons.star, '/top-picks'),
      _NavItem('Correct Score', Icons.my_location, '/correct-score'),
      _NavItem('Scorer', Icons.directions_run, '/anytime-scorer'),
      _NavItem('Markets', Icons.trending_up, '/market-picks'),
      _NavItem('Combo', Icons.layers, '/combo'),
      _NavItem('Won Slips', Icons.emoji_events, '/won-slips'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Navigate', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 12),
        ...items.map((item) => _buildNavTile(context, item)),
      ],
    );
  }

  Widget _buildNavTile(BuildContext context, _NavItem item) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(item.icon, color: AppColors.blue),
        title: Text(item.label, style: const TextStyle(fontWeight: FontWeight.w600)),
        trailing: const Icon(Icons.chevron_right, size: 18),
        onTap: () => Navigator.of(context).pushNamed(item.route),
      ),
    );
  }
}

class _StatItem {
  final String label, value;
  final IconData icon;
  final Color color;
  _StatItem(this.label, this.value, this.icon, this.color);
}

class _NavItem {
  final String label, route;
  final IconData icon;
  _NavItem(this.label, this.icon, this.route);
}
