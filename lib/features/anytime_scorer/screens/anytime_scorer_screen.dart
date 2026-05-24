import 'package:flutter/material.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/endpoints.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/storage/local_storage.dart';
import '../../../shared/widgets/date_picker_bar.dart';
import '../../../shared/widgets/team_logo.dart';

class AnytimeScorerScreen extends StatefulWidget {
  const AnytimeScorerScreen({super.key});

  @override
  State<AnytimeScorerScreen> createState() => _AnytimeScorerScreenState();
}

class _AnytimeScorerScreenState extends State<AnytimeScorerScreen> {
  final _api = ApiClient();
  List _matches = [];
  bool _loading = true;
  String _date = '';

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
    setState(() => _loading = true);
    try {
      final res = await _api.get(Endpoints.anytimeScorer, params: {'date': _date});
      setState(() {
        _matches = res.data['matches'] ?? [];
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
        title: const Text('Anytime Scorer'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: DatePickerBar(
              selectedDate: _date,
              onDateChanged: (d) {
                _date = d;
                LocalStorage.setSelectedDate(d);
                _load();
              }),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _matches.isEmpty
              ? const Center(child: Text('No scorer predictions for this date.'))
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: _matches.length,
                    itemBuilder: (_, i) => _buildMatchCard(_matches[i]),
                  ),
                ),
    );
  }

  Widget _buildMatchCard(Map match) {
    final scorers = List.from(match['scorers'] ?? []);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              TeamLogo(url: match['home_logo'], size: 22),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${match['home_team']} vs ${match['away_team']}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              TeamLogo(url: match['away_logo'], size: 22),
            ]),
            const SizedBox(height: 4),
            Text(
              '${match['match_time'] ?? ''} · ${match['competition'] ?? ''}',
              style: const TextStyle(fontSize: 11, color: AppColors.blue, fontWeight: FontWeight.w600),
            ),
            if (scorers.isNotEmpty) ...[
              const Divider(height: 16),
              ...scorers.map((s) => _buildScorerRow(s)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildScorerRow(Map scorer) {
    final prob = (scorer['probability'] as num?)?.toDouble() ?? 0;
    final correct = scorer['is_correct'];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              scorer['shirt_number']?.toString() ?? '?',
              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(scorer['name'] ?? '-',
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        ),
        Text('${prob.toStringAsFixed(0)}%',
            style: const TextStyle(
                fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.blue)),
        if (correct == true) ...[
          const SizedBox(width: 6),
          const Icon(Icons.check_circle, size: 16, color: AppColors.green),
        ] else if (correct == false) ...[
          const SizedBox(width: 6),
          const Icon(Icons.cancel, size: 16, color: AppColors.red),
        ],
      ]),
    );
  }
}
