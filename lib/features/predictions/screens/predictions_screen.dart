import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/storage/local_storage.dart';
import '../../../shared/widgets/date_picker_bar.dart';
import '../../../shared/widgets/team_logo.dart';
import '../../../shared/widgets/form_dots.dart';
import '../models/prediction_model.dart';
import '../services/predictions_service.dart';

class PredictionsScreen extends StatefulWidget {
  const PredictionsScreen({super.key});

  @override
  State<PredictionsScreen> createState() => _PredictionsScreenState();
}

class _PredictionsScreenState extends State<PredictionsScreen> {
  final _service = PredictionsService();
  List<PredictionModel> _predictions = [];
  bool _loading = true;
  String _date = '';
  String? _error;

  @override
  void initState() {
    super.initState();
    _initDate();
  }

  Future<void> _initDate() async {
    _date = await LocalStorage.getSelectedDate();
    try {
      final check = await _service.fetchPredictions(date: _date, pageSize: 1);
      if ((check['total'] as int) == 0) {
        final nearest = await _findNearestDateWithPredictions();
        if (nearest != null) {
          _date = nearest;
          LocalStorage.setSelectedDate(_date);
        }
      }
    } catch (_) {}
    _load();
  }

  Future<String?> _findNearestDateWithPredictions() async {
    final today = DateTime.now();
    for (final offset in [1, -1, 2, -2, 3, -3]) {
      final candidate = today.add(Duration(days: offset)).toIso8601String().substring(0, 10);
      try {
        final result = await _service.fetchPredictions(date: candidate, pageSize: 1);
        if ((result['total'] as int) > 0) return candidate;
      } catch (_) {}
    }
    return null;
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final result = await _service.fetchPredictions(date: _date, pageSize: 100);
      setState(() {
        _predictions = result['predictions'];
        _loading = false;
      });
    } catch (e) {
      setState(() { _loading = false; _error = e.toString(); });
    }
  }

  void _onDateChanged(String date) {
    _date = date;
    LocalStorage.setSelectedDate(date);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Match Predictions'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: DatePickerBar(
            selectedDate: _date,
            onDateChanged: _onDateChanged,
          ),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? _buildError()
              : _predictions.isEmpty
              ? _buildEmpty()
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.separated(
                    padding: const EdgeInsets.all(12),
                    itemCount: _predictions.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, i) => _buildRow(_predictions[i]),
                  ),
                ),
    );
  }

  Widget _buildError() => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off, size: 52, color: Colors.red),
              const SizedBox(height: 12),
              const Text('Failed to load predictions',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Text(_error ?? '', style: const TextStyle(fontSize: 11),
                  textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: _load, child: const Text('Retry')),
            ],
          ),
        ),
      );

  Widget _buildEmpty() => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.sports_soccer,
                size: 52,
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3)),
            const SizedBox(height: 12),
            Text('No predictions for $_date',
                style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      );

  Widget _buildRow(PredictionModel p) {
    final isFinished = p.isFinished;
    final correctWinner =
        isFinished && p.actualWinner != null && p.winner == p.actualWinner;
    final wrongWinner =
        isFinished && p.actualWinner != null && p.winner != p.actualWinner;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            // Time
            SizedBox(
              width: 40,
              child: Text(
                p.matchTime ?? '--:--',
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(width: 8),
            // Match info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Competition
                  Text(p.competition,
                      style: const TextStyle(
                          fontSize: 9, color: AppColors.blue, fontWeight: FontWeight.w600),
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  // Teams
                  _buildTeamRow(p.homeLogo, p.homeTeam, p.homeForm),
                  const SizedBox(height: 2),
                  _buildTeamRow(p.awayLogo, p.awayTeam, p.awayForm),
                ],
              ),
            ),
            const SizedBox(width: 8),
            // Predicted score + pick
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(p.predictedScore,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                const SizedBox(height: 4),
                _buildWinnerChip(p.winnerLabel, correctWinner, wrongWinner),
                if (p.displayOdds != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    p.displayOdds!.toStringAsFixed(2),
                    style: const TextStyle(
                        fontSize: 10, color: AppColors.green, fontWeight: FontWeight.w600),
                  ),
                ],
              ],
            ),
            const SizedBox(width: 8),
            // FT result
            SizedBox(
              width: 36,
              child: Text(
                p.actualResult ?? '',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: correctWinner ? AppColors.green : AppColors.lightTextSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTeamRow(String? logo, String name, List<String> form) {
    return Row(
      children: [
        TeamLogo(url: logo, size: 18),
        const SizedBox(width: 6),
        Expanded(
          child: Text(name,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
              overflow: TextOverflow.ellipsis),
        ),
        if (form.isNotEmpty) FormDots(form: form),
      ],
    );
  }

  Widget _buildWinnerChip(String label, bool correct, bool wrong) {
    Color bg = AppColors.blue;
    if (correct) bg = AppColors.green;
    if (wrong) bg = AppColors.red;
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      child: Center(
        child: Text(label,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.w800, fontSize: 11)),
      ),
    );
  }
}
