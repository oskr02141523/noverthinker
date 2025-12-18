import 'package:equatable/equatable.dart';

/// Analytics Domain Entity
/// Complete analytics panels for agent view
class PlayerAnalytics extends Equatable {
  final String playerId;
  final PerformancePanel performancePanel;
  final ConsistencyPanel consistencyPanel;
  final WorkRatePanel workRatePanel;
  final RiskPanel riskPanel;
  final DateTime calculatedAt;

  const PlayerAnalytics({
    required this.playerId,
    required this.performancePanel,
    required this.consistencyPanel,
    required this.workRatePanel,
    required this.riskPanel,
    required this.calculatedAt,
  });

  @override
  List<Object?> get props => [
        playerId,
        performancePanel,
        consistencyPanel,
        workRatePanel,
        riskPanel,
        calculatedAt,
      ];
}

/// Performance Panel (NovaScore Breakdown)
class PerformancePanel extends Equatable {
  final double overallScore;
  final double matchScore;
  final double taskScore;
  final double videoScore;
  final double physicalScore;

  const PerformancePanel({
    required this.overallScore,
    required this.matchScore,
    required this.taskScore,
    required this.videoScore,
    required this.physicalScore,
  });

  /// Get breakdown as percentages (for pie chart)
  Map<String, double> get breakdown => {
        'Match': matchScore,
        'Task': taskScore,
        'Video': videoScore,
        'Physical': physicalScore,
      };

  @override
  List<Object?> get props => [
        overallScore,
        matchScore,
        taskScore,
        videoScore,
        physicalScore,
      ];
}

/// Consistency Panel (6-8 week variance)
class ConsistencyPanel extends Equatable {
  final int score; // 0-100
  final ConsistencyLevel level;
  final ConsistencyTrend trend;
  final double avgWeeklyChange;

  const ConsistencyPanel({
    required this.score,
    required this.level,
    required this.trend,
    required this.avgWeeklyChange,
  });

  @override
  List<Object?> get props => [score, level, trend, avgWeeklyChange];
}

enum ConsistencyLevel {
  high, // 85-100: <5 pts/week variance
  medium, // 60-84: 5-15 pts/week variance
  low, // 0-59: >15 pts/week variance
}

enum ConsistencyTrend {
  improving,
  stable,
  declining,
}

/// Work Rate Panel
class WorkRatePanel extends Equatable {
  final int score; // 0-100
  final WorkRateLevel level;
  final int attendanceScore; // 40% weight
  final int taskCompletionScore; // 30% weight
  final int uploadFrequencyScore; // 20% weight
  final int disciplineScore; // 10% weight

  const WorkRatePanel({
    required this.score,
    required this.level,
    required this.attendanceScore,
    required this.taskCompletionScore,
    required this.uploadFrequencyScore,
    required this.disciplineScore,
  });

  /// Get breakdown for display
  Map<String, int> get breakdown => {
        'Attendance': attendanceScore,
        'Tasks': taskCompletionScore,
        'Uploads': uploadFrequencyScore,
        'Discipline': disciplineScore,
      };

  @override
  List<Object?> get props => [
        score,
        level,
        attendanceScore,
        taskCompletionScore,
        uploadFrequencyScore,
        disciplineScore,
      ];
}

enum WorkRateLevel {
  elite, // 90-100
  high, // 75-89
  medium, // 60-74
  low, // 0-59
}

/// Risk Panel (AGENT-ONLY)
class RiskPanel extends Equatable {
  final RiskLevel overallRisk;
  final int riskIndex; // 0-8
  final RiskFactors factors;

  const RiskPanel({
    required this.overallRisk,
    required this.riskIndex,
    required this.factors,
  });

  @override
  List<Object?> get props => [overallRisk, riskIndex, factors];
}

enum RiskLevel {
  low, // 0-1 index
  medium, // 2-3 index
  high, // 4-8 index
}

/// Risk Factors Breakdown
class RiskFactors extends Equatable {
  final RiskFactorLevel consistency; // 0-2 pts
  final RiskFactorLevel discipline; // 0-2 pts
  final RiskFactorLevel engagement; // 0-2 pts
  final RiskFactorLevel availability; // 0-2 pts

  const RiskFactors({
    required this.consistency,
    required this.discipline,
    required this.engagement,
    required this.availability,
  });

  /// Total risk index (sum of all factors)
  int get totalIndex {
    int total = 0;
    total += consistency == RiskFactorLevel.low
        ? 0
        : consistency == RiskFactorLevel.medium
            ? 1
            : 2;
    total += discipline == RiskFactorLevel.low
        ? 0
        : discipline == RiskFactorLevel.medium
            ? 1
            : 2;
    total += engagement == RiskFactorLevel.low
        ? 0
        : engagement == RiskFactorLevel.medium
            ? 1
            : 2;
    total += availability == RiskFactorLevel.low
        ? 0
        : availability == RiskFactorLevel.medium
            ? 1
            : 2;
    return total;
  }

  @override
  List<Object?> get props => [consistency, discipline, engagement, availability];
}

enum RiskFactorLevel {
  low, // 0 pts
  medium, // 1 pt
  high, // 2 pts
}