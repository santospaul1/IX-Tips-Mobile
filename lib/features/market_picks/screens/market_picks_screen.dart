import 'package:flutter/material.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/endpoints.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/team_logo.dart';
import '../../../shared/widgets/confidence_bar.dart';
import '../../../shared/widgets/network_error.dart';

class MarketPicksScreen extends StatefulWidget {
  const MarketPicksScreen({super.key});

  @override
  State<MarketPicksScreen> createState() => _MarketPicksScreenState();
}

class _MarketPicksScreenState extends State<MarketPicksScreen> {
  final _api = ApiClient();
  List _picks = [];
  List _groups = [];
  String _group = 'goals';
  String _scope = 'today';
  bool _loading = true;
  bool _error = false;

  static const _scopes = [
    ('today', 'Today'), ('tomorrow', 'Tomorrow'), ('weekend', 'Weekend'), ('all', 'All'),
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final res = await _api.get(Endpoints.marketPicks,
          params: {'group': _group, 'scope': _scope});
      setState(() {
        _picks = res.data['picks'] ?? [];
        _groups = res.data['market_groups'] ?? [];
        _loading = false;
      });
    } catch (_) {
      setState(() { _loading = false; _error = true; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Market Picks'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(96),
          child: Column(children: [
            _buildGroupTabs(),
            _buildScopeTabs(),
          ]),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error
              ? NetworkError(onRetry: _load)
              : _picks.isEmpty
              ? const Center(child: Text('No market picks available.'))
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: _picks.length,
                    itemBuilder: (_, i) => _buildPickCard(_picks[i]),
                  ),
                ),
    );
  }

  Widget _buildGroupTabs() {
    final groups = _groups.isNotEmpty
        ? _groups
        : [
            {'key': 'goals', 'label': 'Goals'},
            {'key': 'result', 'label': 'Result'},
            {'key': 'cards', 'label': 'Cards'},
          ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
      child: Row(
        children: groups.map<Widget>((g) {
          final selected = _group == g['key'];
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(g['label'] ?? g['key']),
              selected: selected,
              selectedColor: AppColors.blue,
              labelStyle: TextStyle(
                  color: selected ? Colors.white : null,
                  fontWeight: FontWeight.w600, fontSize: 12),
              onSelected: (_) {
                setState(() => _group = g['key']);
                _load();
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildScopeTabs() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 6),
      child: Row(
        children: _scopes.map((s) {
          final selected = _scope == s.$1;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(s.$2),
              selected: selected,
              selectedColor: AppColors.lightBlue,
              labelStyle: TextStyle(
                  color: selected ? AppColors.blue : null,
                  fontWeight: FontWeight.w600, fontSize: 11),
              onSelected: (_) {
                setState(() => _scope = s.$1);
                _load();
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildPickCard(Map pick) {
    final isCorrect = pick['is_correct'];
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(children: [
          // Team logos
          Column(children: [
            TeamLogo(url: pick['home_logo'], size: 20),
            const SizedBox(height: 4),
            TeamLogo(url: pick['away_logo'], size: 20),
          ]),
          const SizedBox(width: 10),
          // Match info
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                '${pick['home_team']} vs ${pick['away_team']}',
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                '${pick['competition'] ?? ''} · ${pick['match_date'] ?? ''}',
                style: const TextStyle(fontSize: 10, color: AppColors.blue),
              ),
            ]),
          ),
          const SizedBox(width: 8),
          // Tip + confidence
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                  color: AppColors.lightBlue, borderRadius: BorderRadius.circular(20)),
              child: Text(pick['tip'] ?? '-',
                  style: const TextStyle(
                      color: AppColors.blue, fontWeight: FontWeight.w800, fontSize: 11)),
            ),
            const SizedBox(height: 4),
            ConfidenceBar(
                value: (pick['confidence'] as num?)?.toDouble() ?? 0, width: 60, height: 14),
            if (pick['odds'] != null) ...[
              const SizedBox(height: 2),
              Text('@${(pick['odds'] as num).toStringAsFixed(2)}',
                  style: const TextStyle(
                      fontSize: 10, color: AppColors.green, fontWeight: FontWeight.w700)),
            ],
          ]),
          if (isCorrect != null) ...[
            const SizedBox(width: 8),
            Icon(
              isCorrect == true ? Icons.check_circle : Icons.cancel,
              color: isCorrect == true ? AppColors.green : AppColors.red,
              size: 18,
            ),
          ],
        ]),
      ),
    );
  }
}
