import 'package:flutter/material.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/endpoints.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/storage/local_storage.dart';
import '../../../shared/widgets/date_picker_bar.dart';
import '../../../shared/widgets/team_logo.dart';
import '../../../shared/widgets/network_error.dart';

class ComboScreen extends StatefulWidget {
  const ComboScreen({super.key});

  @override
  State<ComboScreen> createState() => _ComboScreenState();
}

class _ComboScreenState extends State<ComboScreen> {
  final _api = ApiClient();
  List _slips = [];
  bool _loading = true;
  bool _error = false;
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
    setState(() { _loading = true; _error = false; });
    try {
      final res = await _api.get(Endpoints.combo, params: {'date': _date});
      setState(() {
        _slips = res.data['slips'] ?? [];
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
        title: const Text('Combo Slips'),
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
          : _error
              ? NetworkError(onRetry: _load)
              : _slips.isEmpty
              ? const Center(child: Text('No combo slips for this date.'))
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: _slips.length,
                    itemBuilder: (_, i) => _buildSlipCard(_slips[i]),
                  ),
                ),
    );
  }

  Widget _buildSlipCard(Map slip) {
    final legs = List.from(slip['legs'] ?? []);
    final odds = (slip['combined_odds'] as num?)?.toStringAsFixed(2) ?? '-';
    final conf = (slip['average_confidence'] as num?)?.toStringAsFixed(0) ?? '-';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(children: [
        // Header
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.blue.withOpacity(0.08),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: Row(children: [
            Expanded(
              child: Text(slip['name'] ?? 'Combo',
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
            ),
            _pill('Odds $odds', AppColors.blue),
            const SizedBox(width: 6),
            _pill('$conf% conf', AppColors.green),
          ]),
        ),
        // Legs
        ...legs.map((leg) => _buildLegRow(leg)),
      ]),
    );
  }

  Widget _buildLegRow(Map leg) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Row(children: [
        TeamLogo(url: leg['home_logo'], size: 18),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            '${leg['home_team']} vs ${leg['away_team']}',
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        TeamLogo(url: leg['away_logo'], size: 18),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
              color: AppColors.lightBlue, borderRadius: BorderRadius.circular(12)),
          child: Text(leg['tip'] ?? '-',
              style: const TextStyle(
                  color: AppColors.blue, fontWeight: FontWeight.w800, fontSize: 11)),
        ),
        if (leg['odds'] != null) ...[
          const SizedBox(width: 6),
          Text('@${(leg['odds'] as num).toStringAsFixed(2)}',
              style: const TextStyle(
                  fontSize: 10, color: AppColors.green, fontWeight: FontWeight.w700)),
        ],
      ]),
    );
  }

  Widget _pill(String text, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Text(text,
            style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w700)),
      );
}
