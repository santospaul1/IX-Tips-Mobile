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
  String? _error;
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
    setState(() { _loading = true; _error = null; });
    try {
      final res = await _api.get(Endpoints.anytimeScorer, params: {'date': _date});
      setState(() {
        _matches = res.data['matches'] ?? [];
        _loading = false;
      });
    } catch (e) {
      setState(() { _loading = false; _error = e.toString(); });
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
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.wifi_off, size: 48, color: Colors.red),
                        const SizedBox(height: 12),
                        Text(_error!, textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 12)),
                        const SizedBox(height: 16),
                        ElevatedButton(onPressed: _load, child: const Text('Retry')),
                      ],
                    ),
                  ),
                )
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
    final topPick = match['top_pick'] as Map?;
    final alternates = List<Map>.from(match['alternates'] ?? []);
    final actualScore = match['actual_score'] as String?;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Match header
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
            Row(children: [
              Text(
                '${match['match_time'] ?? ''} · ${match['competition'] ?? ''}',
                style: const TextStyle(
                    fontSize: 11, color: AppColors.blue, fontWeight: FontWeight.w600),
              ),
              if (actualScore != null) ...[
                const Spacer(),
                Text('FT $actualScore',
                    style: const TextStyle(
                        fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.green)),
              ],
            ]),
            if (topPick != null) ...[
              const Divider(height: 16),
              // Top pick label
              const Text('Top Pick',
                  style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppColors.blue,
                      letterSpacing: 0.5)),
              const SizedBox(height: 6),
              _buildPlayerRow(topPick, isTop: true),
              if (alternates.isNotEmpty) ...[
                const SizedBox(height: 8),
                const Text('Alternates',
                    style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: AppColors.lightTextSecondary,
                        letterSpacing: 0.5)),
                const SizedBox(height: 4),
                ...alternates.map((p) => _buildPlayerRow(p, isTop: false)),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPlayerRow(Map player, {required bool isTop}) {
    final name = player['name'] as String? ?? '-';
    final goals = player['goals'] as int? ?? 0;
    final side = player['side'] as String? ?? '';
    final didScore = player['did_score'] as bool?;

    Color? statusColor;
    IconData? statusIcon;
    if (didScore == true) {
      statusColor = AppColors.green;
      statusIcon = Icons.check_circle;
    } else if (didScore == false) {
      statusColor = AppColors.red;
      statusIcon = Icons.cancel;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(children: [
        // Side indicator dot
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: side == 'home' ? AppColors.blue : AppColors.green,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            name,
            style: TextStyle(
              fontWeight: isTop ? FontWeight.w700 : FontWeight.w500,
              fontSize: isTop ? 14 : 12,
            ),
          ),
        ),
        // Season goals
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: AppColors.lightBlue,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text('$goals G',
              style: const TextStyle(
                  color: AppColors.blue, fontSize: 11, fontWeight: FontWeight.w700)),
        ),
        if (statusIcon != null) ...[
          const SizedBox(width: 6),
          Icon(statusIcon, color: statusColor, size: 16),
        ],
      ]),
    );
  }
}
