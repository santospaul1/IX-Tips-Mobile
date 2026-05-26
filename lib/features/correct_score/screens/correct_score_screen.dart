import 'package:flutter/material.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/endpoints.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/storage/local_storage.dart';
import '../../../shared/widgets/date_picker_bar.dart';
import '../../../shared/widgets/team_logo.dart';
import '../../../shared/widgets/network_error.dart';

class CorrectScoreScreen extends StatefulWidget {
  const CorrectScoreScreen({super.key});

  @override
  State<CorrectScoreScreen> createState() => _CorrectScoreScreenState();
}

class _CorrectScoreScreenState extends State<CorrectScoreScreen> {
  final _api = ApiClient();
  List _predictions = [];
  Map<String, dynamic>? _stats;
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
      final res = await _api.get(Endpoints.correctScore, params: {'date': _date});
      setState(() {
        _predictions = res.data['predictions'] ?? [];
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
        title: const Text('Correct Score'),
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
              : RefreshIndicator(
              onRefresh: _load,
              child: CustomScrollView(slivers: [
                if (_stats != null && (_stats!['finished'] ?? 0) > 0)
                  SliverToBoxAdapter(child: _buildStats()),
                _predictions.isEmpty
                    ? const SliverFillRemaining(
                        child: Center(child: Text('No predictions for this date.')))
                    : SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (_, i) => _buildCard(_predictions[i]),
                          childCount: _predictions.length,
                        ),
                      ),
              ]),
            ),
    );
  }

  Widget _buildStats() {
    final s = _stats!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(children: [
          _chip('Settled', '${s['finished']}', AppColors.blue),
          const SizedBox(width: 8),
          _chip('Top Pick ✓', '${s['top_correct']}',
              AppColors.green, suffix: s['top_accuracy'] != null ? ' (${s['top_accuracy']}%)' : ''),
          const SizedBox(width: 8),
          _chip('Any Pick ✓', '${s['any_correct']}',
              AppColors.green, suffix: s['any_accuracy'] != null ? ' (${s['any_accuracy']}%)' : ''),
        ]),
      ),
    );
  }

  Widget _chip(String label, String value, Color color, {String suffix = ''}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Text('$label ', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
        Text(value + suffix,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: color)),
      ]),
    );
  }

  Widget _buildCard(Map match) {
    final topScore = match['top_score'];
    final otherScores = List.from(match['other_scores'] ?? []);
    final topCorrect = match['top_correct'] == true;
    final anyCorrect = match['any_correct'] == true;
    final isFinished = match['is_finished'] == true;
    final actualScore = match['actual_score'];

    return Card(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header row
            Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(
                    '${match['match_time'] ?? ''} · ${match['competition'] ?? ''}',
                    style: const TextStyle(fontSize: 11, color: AppColors.blue, fontWeight: FontWeight.w600),
                  ),
                ]),
              ),
              if (isFinished && actualScore != null)
                _buildResultBadge(actualScore, topCorrect, anyCorrect),
            ]),
            const SizedBox(height: 10),
            // Teams
            Row(children: [
              TeamLogo(url: match['home_logo'], size: 26),
              const SizedBox(width: 8),
              Expanded(
                child: Text(match['home_team'] ?? '',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                    overflow: TextOverflow.ellipsis),
              ),
              Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    shape: BoxShape.circle),
                child: const Center(
                    child: Text('vs', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800))),
              ),
              Expanded(
                child: Text(match['away_team'] ?? '',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                    textAlign: TextAlign.right,
                    overflow: TextOverflow.ellipsis),
              ),
              const SizedBox(width: 8),
              TeamLogo(url: match['away_logo'], size: 26),
            ]),
            const SizedBox(height: 12),
            // Scoreline chips
            Wrap(spacing: 8, runSpacing: 6, children: [
              _scoreChip(topScore?['score'] ?? '-', isPrimary: true, isCorrect: topCorrect),
              ...otherScores.map((s) => _scoreChip(
                    s['score'] ?? '-',
                    isCorrect: isFinished && actualScore == s['score'],
                  )),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _scoreChip(String score, {bool isPrimary = false, bool isCorrect = false}) {
    Color bg;
    Color textColor;
    if (isCorrect) {
      bg = AppColors.greenBg;
      textColor = AppColors.green;
    } else if (isPrimary) {
      bg = AppColors.lightBlue;
      textColor = AppColors.blue;
    } else {
      bg = Theme.of(context).colorScheme.surfaceContainerHighest;
      textColor = Theme.of(context).colorScheme.onSurface;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: isCorrect ? Border.all(color: AppColors.green.withOpacity(0.4)) : null,
      ),
      child: Text(score,
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: textColor)),
    );
  }

  Widget _buildResultBadge(String score, bool topCorrect, bool anyCorrect) {
    final won = topCorrect || anyCorrect;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: won ? AppColors.greenBg : AppColors.redBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: (won ? AppColors.green : AppColors.red).withOpacity(0.3)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(won ? Icons.check_circle : Icons.cancel,
            size: 14, color: won ? AppColors.green : AppColors.red),
        const SizedBox(width: 4),
        Text(score,
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: won ? AppColors.green : AppColors.red)),
      ]),
    );
  }
}
