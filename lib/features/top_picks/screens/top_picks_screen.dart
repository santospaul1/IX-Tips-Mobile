import 'package:flutter/material.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/endpoints.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/storage/local_storage.dart';
import '../../../shared/widgets/date_picker_bar.dart';
import '../../../shared/widgets/team_logo.dart';
import '../../../shared/widgets/confidence_bar.dart';
import '../../../shared/widgets/network_error.dart';

class TopPicksScreen extends StatefulWidget {
  const TopPicksScreen({super.key});

  @override
  State<TopPicksScreen> createState() => _TopPicksScreenState();
}

class _TopPicksScreenState extends State<TopPicksScreen> {
  final _api = ApiClient();
  List _picks = [];
  Map<String, dynamic>? _stats;
  bool _loading = true;
  bool _error = false;
  String _date = '';
  String _variant = '1';

  static const _variants = [
    ('1', 'Sure 1'), ('2', 'Sure 2'), ('3', 'Running Bet'), ('4', 'Mshipi')
  ];

  @override
  void initState() {
    super.initState();
    _initDate();
  }

  Future<void> _initDate() async {
    _date = await LocalStorage.getSelectedDate();
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = false; });
    try {
      final res = await _api.get(Endpoints.topPicks,
          params: {'date': _date, 'variant': _variant});
      setState(() {
        _picks = res.data['picks'] ?? [];
        _stats = res.data['stats'];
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
        title: const Text('Top Picks'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(104),
          child: Column(
            children: [
              DatePickerBar(selectedDate: _date, onDateChanged: (d) {
                _date = d;
                LocalStorage.setSelectedDate(d);
                _load();
              }),
              _buildVariantTabs(),
            ],
          ),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error
              ? NetworkError(onRetry: _load)
              : RefreshIndicator(
              onRefresh: _load,
              child: CustomScrollView(
                slivers: [
                  if (_stats != null)
                    SliverToBoxAdapter(child: _buildStatsStrip()),
                  _picks.isEmpty
                      ? const SliverFillRemaining(
                          child: Center(child: Text('No picks for this date.')))
                      : SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (_, i) => _buildPickCard(_picks[i]),
                            childCount: _picks.length,
                          ),
                        ),
                ],
              ),
            ),
    );
  }

  Widget _buildVariantTabs() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        children: _variants.map((v) {
          final selected = _variant == v.$1;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(v.$2),
              selected: selected,
              selectedColor: AppColors.blue,
              labelStyle: TextStyle(
                color: selected ? Colors.white : null,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
              onSelected: (_) {
                setState(() => _variant = v.$1);
                _load();
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildStatsStrip() {
    final s = _stats!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _chip('Total', '${s['total']}', AppColors.blue),
            const SizedBox(width: 8),
            _chip('Settled', '${s['settled']}', AppColors.lightTextSecondary),
            const SizedBox(width: 8),
            _chip('Won', '${s['won']}', AppColors.green),
            if (s['accuracy'] != null) ...[
              const SizedBox(width: 8),
              _chip('Accuracy', '${s['accuracy']}%', AppColors.green),
            ],
          ],
        ),
      ),
    );
  }

  Widget _chip(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$label ', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
          Text(value,
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: color)),
        ],
      ),
    );
  }

  Widget _buildPickCard(Map pick) {
    final isCorrect = pick['is_correct'];
    Color? accentColor;
    IconData? statusIcon;
    if (isCorrect == true) {
      accentColor = AppColors.green;
      statusIcon = Icons.check_circle;
    } else if (isCorrect == false) {
      accentColor = AppColors.red;
      statusIcon = Icons.cancel;
    }

    return Card(
      margin: const EdgeInsets.fromLTRB(12, 6, 12, 0),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                TeamLogo(url: pick['home_logo'], size: 22),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${pick['home_team']} vs ${pick['away_team']}',
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                TeamLogo(url: pick['away_logo'], size: 22),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _buildTipChip(pick['tip'] ?? '-'),
                const SizedBox(width: 10),
                ConfidenceBar(value: (pick['confidence'] as num?)?.toDouble() ?? 0),
                const Spacer(),
                if (pick['odds'] != null)
                  Text(
                    '@${(pick['odds'] as num).toStringAsFixed(2)}',
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.blue),
                  ),
                if (statusIcon != null) ...[
                  const SizedBox(width: 8),
                  Icon(statusIcon, color: accentColor, size: 20),
                ],
              ],
            ),
            if (pick['actual_score'] != null) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  Text('FT: ',
                      style: TextStyle(
                          fontSize: 11,
                          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5))),
                  Text(
                    pick['actual_score'],
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: accentColor ?? AppColors.blue),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTipChip(String tip) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.lightBlue,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(tip,
          style: const TextStyle(
              color: AppColors.blue, fontWeight: FontWeight.w800, fontSize: 12)),
    );
  }
}
