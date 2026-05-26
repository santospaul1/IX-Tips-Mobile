import 'package:flutter/material.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/endpoints.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/storage/local_storage.dart';
import '../../../shared/widgets/date_picker_bar.dart';
import '../../../shared/widgets/team_logo.dart';
import '../../../shared/widgets/network_error.dart';

class WonSlipsScreen extends StatefulWidget {
  const WonSlipsScreen({super.key});

  @override
  State<WonSlipsScreen> createState() => _WonSlipsScreenState();
}

class _WonSlipsScreenState extends State<WonSlipsScreen> {
  final _api = ApiClient();
  List _picks = [];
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
    setState(() => _loading = true);
    try {
      final res = await _api.get(Endpoints.wonSlips, params: {'date': _date});
      setState(() {
        _picks = res.data['won_picks'] ?? [];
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
        title: const Text('Won Slips'),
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
              : _picks.isEmpty
              ? Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.emoji_events,
                        size: 52,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withOpacity(0.3)),
                    const SizedBox(height: 12),
                    Text('No won picks for $_date',
                        style: Theme.of(context).textTheme.bodySmall),
                  ]),
                )
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: _picks.length,
                    itemBuilder: (_, i) => _buildCard(_picks[i]),
                  ),
                ),
    );
  }

  Widget _buildCard(Map pick) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Stack(
          clipBehavior: Clip.none,
          children: [
            TeamLogo(url: pick['home_logo'], size: 32),
            Positioned(
              right: -10,
              bottom: 0,
              child: TeamLogo(url: pick['away_logo'], size: 22),
            ),
          ],
        ),
        title: Text(
          '${pick['home_team']} vs ${pick['away_team']}',
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          pick['variant_label'] ?? '',
          style: const TextStyle(fontSize: 11, color: AppColors.blue),
        ),
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
                color: AppColors.greenBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.green.withOpacity(0.3))),
            child: Text(pick['tip'] ?? '-',
                style: const TextStyle(
                    color: AppColors.green,
                    fontWeight: FontWeight.w800,
                    fontSize: 12)),
          ),
          if (pick['odds'] != null) ...[
            const SizedBox(width: 6),
            Text('@${(pick['odds'] as num).toStringAsFixed(2)}',
                style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.green,
                    fontWeight: FontWeight.w700)),
          ],
        ]),
      ),
    );
  }
}
