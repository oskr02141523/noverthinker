import 'package:equatable/equatable.dart';

/// Player Domain Entity
/// Represents a youth football player in the NoverThinker system
class Player extends Equatable {
  final String playerId;
  final String firstName;
  final String lastName;
  final int age;
  final DateTime dateOfBirth;
  final String position;
  final String team;
  final String club;
  final String region;
  final double novaScore;
  final double novaScoreTrend;
  final double starRating;
  final int disciplineScore;
  final String profilePicture;
  final PlayerAttributes attributes;
  final List<String> badges;
  final int followersCount;
  final int totalMatches;
  final int totalEvents;
  final DateTime lastActivity;

  const Player({
    required this.playerId,
    required this.firstName,
    required this.lastName,
    required this.age,
    required this.dateOfBirth,
    required this.position,
    required this.team,
    required this.club,
    required this.region,
    required this.novaScore,
    required this.novaScoreTrend,
    required this.starRating,
    required this.disciplineScore,
    required this.profilePicture,
    required this.attributes,
    required this.badges,
    required this.followersCount,
    required this.totalMatches,
    required this.totalEvents,
    required this.lastActivity,
  });

  /// Full name getter
  String get fullName => '$firstName $lastName';

  /// Is trending up? (positive trend)
  bool get isTrendingUp => novaScoreTrend > 0;

  /// Is trending down? (negative trend)
  bool get isTrendingDown => novaScoreTrend < 0;

  /// Get NovaScore category
  String get novaScoreCategory {
    if (novaScore >= 90) return 'Excellent';
    if (novaScore >= 75) return 'Good';
    if (novaScore >= 60) return 'Average';
    if (novaScore >= 50) return 'Below Average';
    return 'Poor';
  }

  /// Get risk level (simplified - full calculation in analytics)
  String get riskLevel {
    if (disciplineScore >= 90 && novaScoreTrend >= 0) return 'LOW';
    if (disciplineScore >= 75) return 'MEDIUM';
    return 'HIGH';
  }

  @override
  List<Object?> get props => [
        playerId,
        firstName,
        lastName,
        age,
        dateOfBirth,
        position,
        team,
        club,
        region,
        novaScore,
        novaScoreTrend,
        starRating,
        disciplineScore,
        profilePicture,
        attributes,
        badges,
        followersCount,
        totalMatches,
        totalEvents,
        lastActivity,
      ];
}

/// Player Attributes (Physical + Position-Specific)
class PlayerAttributes extends Equatable {
  // Physical Attributes (same for all positions)
  final int pace;
  final int agility;
  final int strength;
  final int endurance;

  // Position-Specific Attributes (vary by position)
  final Map<String, int> positionSpecific;

  const PlayerAttributes({
    required this.pace,
    required this.agility,
    required this.strength,
    required this.endurance,
    required this.positionSpecific,
  });

  /// Get position-specific attribute value
  int? getPositionAttribute(String attributeName) {
    return positionSpecific[attributeName];
  }

  /// Get all attributes as a map (for display)
  Map<String, int> get allAttributes {
    return {
      'Pace': pace,
      'Agility': agility,
      'Strength': strength,
      'Endurance': endurance,
      ...positionSpecific,
    };
  }

  @override
  List<Object?> get props => [pace, agility, strength, endurance, positionSpecific];
}