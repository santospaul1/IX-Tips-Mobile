class PredictionModel {
  final int id;
  final String competition;
  final String competitionCode;
  final String? competitionLogo;
  final String matchDate;
  final String? matchTime;
  final String homeTeam;
  final String awayTeam;
  final String? homeLogo;
  final String? awayLogo;
  final List<String> homeForm;
  final List<String> awayForm;
  final int? predictedHomeGoals;
  final int? predictedAwayGoals;
  final String? winner; // H / D / A
  final double? displayOdds;
  final String status;
  final String? actualResult;
  final String? actualWinner;
  final bool winnerCorrect;

  PredictionModel({
    required this.id,
    required this.competition,
    required this.competitionCode,
    this.competitionLogo,
    required this.matchDate,
    this.matchTime,
    required this.homeTeam,
    required this.awayTeam,
    this.homeLogo,
    this.awayLogo,
    required this.homeForm,
    required this.awayForm,
    this.predictedHomeGoals,
    this.predictedAwayGoals,
    this.winner,
    this.displayOdds,
    required this.status,
    this.actualResult,
    this.actualWinner,
    required this.winnerCorrect,
  });

  factory PredictionModel.fromJson(Map<String, dynamic> j) => PredictionModel(
        id: j['id'],
        competition: j['competition'] ?? '',
        competitionCode: j['competition_code'] ?? '',
        competitionLogo: j['competition_logo'],
        matchDate: j['match_date'] ?? '',
        matchTime: j['match_time'],
        homeTeam: j['home_team'] ?? '',
        awayTeam: j['away_team'] ?? '',
        homeLogo: j['home_logo'],
        awayLogo: j['away_logo'],
        homeForm: List<String>.from(j['home_form'] ?? []),
        awayForm: List<String>.from(j['away_form'] ?? []),
        predictedHomeGoals: j['predicted_home_goals'],
        predictedAwayGoals: j['predicted_away_goals'],
        winner: j['winner'],
        displayOdds: (j['display_odds'] as num?)?.toDouble(),
        status: j['status'] ?? 'TIMED',
        actualResult: j['actual_result'],
        actualWinner: j['actual_winner'],
        winnerCorrect: j['winner_correct'] ?? false,
      );

  bool get isFinished => status == 'FINISHED';

  String get predictedScore =>
      (predictedHomeGoals != null && predictedAwayGoals != null)
          ? '$predictedHomeGoals - $predictedAwayGoals'
          : '-';

  String get winnerLabel {
    switch (winner) {
      case 'H':
        return '1';
      case 'D':
        return 'X';
      case 'A':
        return '2';
      default:
        return '-';
    }
  }
}
