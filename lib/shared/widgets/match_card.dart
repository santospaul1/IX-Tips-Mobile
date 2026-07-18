import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import 'team_logo.dart';
import 'form_dots.dart';
import 'confidence_bar.dart';

/// Reusable match card used across predictions, top picks, correct score,
/// and market picks screens. All variants share the same skeleton:
///
///   [kickoff] [Home logo/name/form] [prediction/chip] [FT result]
///   [competition subtitle]
///
/// Every section is optional — the card adapts to whichever data is available.
class MatchCard extends StatelessWidget {
  final String homeTeam;
  final String awayTeam;
  final String? homeLogo;
  final String? awayLogo;
  final List<String>? homeForm;
  final List<String>? awayForm;
  final String? kickoffTime;
  final String? competition;

  /// Predicted score text, e.g. "2 - 1"
  final String? predictedScore;

  /// The prediction chip (H, A, D, Over 2.5, GG, etc.)
  final String? tipLabel;
  final Color? tipColor;
  final bool tipCorrect;
  final bool tipWrong;

  /// FT result display, e.g. "2-1"
  final String? actualResult;
  final bool? resultCorrect;

  /// Display odds, e.g. "2.15"
  final double? displayOdds;

  /// Confidence bar value (0–100). Hidden if null.
  final double? confidence;

  /// If true, the card is in a settled/finished state (shows FT score).
  final bool isFinished;

  final VoidCallback? onTap;

  const MatchCard({
    super.key,
    required this.homeTeam,
    required this.awayTeam,
    this.homeLogo,
    this.awayLogo,
    this.homeForm,
    this.awayForm,
    this.kickoffTime,
    this.competition,
    this.predictedScore,
    this.tipLabel,
    this.tipColor,
    this.tipCorrect = false,
    this.tipWrong = false,
    this.actualResult,
    this.resultCorrect,
    this.displayOdds,
    this.confidence,
    this.isFinished = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final correctWinner = isFinished && resultCorrect == true;
    final wrongWinner = isFinished && resultCorrect == false;

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              // ── Kickoff time ────────────────────────────────────────
              if (kickoffTime != null) ...[
                SizedBox(
                  width: 40,
                  child: Text(
                    kickoffTime!,
                    style: const TextStyle(
                        fontSize: 11, fontWeight: FontWeight.w600),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(width: 8),
              ],

              // ── Match info ──────────────────────────────────────────
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (competition != null)
                      Text(
                        competition!,
                        style: const TextStyle(
                          fontSize: 9,
                          color: AppColors.blue,
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    const SizedBox(height: 4),
                    _teamRow(homeLogo, homeTeam, homeForm),
                    const SizedBox(height: 2),
                    _teamRow(awayLogo, awayTeam, awayForm),
                  ],
                ),
              ),
              const SizedBox(width: 8),

              // ── Prediction / chip ───────────────────────────────────
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (predictedScore != null)
                    Text(
                      predictedScore!,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                  if (tipLabel != null) ...[
                    const SizedBox(height: 4),
                    _resultChip(tipLabel!, correctWinner
                        ? AppColors.green
                        : wrongWinner
                            ? AppColors.red
                            : (tipColor ?? AppColors.blue)),
                  ],
                  if (displayOdds != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      displayOdds!.toStringAsFixed(2),
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.green,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  if (confidence != null) ...[
                    const SizedBox(height: 6),
                    ConfidenceBar(value: confidence!),
                  ],
                ],
              ),

              // ── FT result ───────────────────────────────────────────
              if (actualResult != null) ...[
                const SizedBox(width: 8),
                SizedBox(
                  width: 36,
                  child: Text(
                    actualResult!,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: correctWinner
                          ? AppColors.green
                          : wrongWinner
                              ? AppColors.red
                              : AppColors.lightTextSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _teamRow(String? logo, String name, List<String>? form) {
    return Row(
      children: [
        TeamLogo(url: logo, size: 18),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            name,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (form != null && form.isNotEmpty) FormDots(form: form),
      ],
    );
  }

  Widget _resultChip(String label, Color bg) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      alignment: Alignment.center,
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w800,
          fontSize: 11,
        ),
      ),
    );
  }
}
