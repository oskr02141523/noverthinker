import '../../domain/entities/player.dart';

/// Player Model (Data Layer)
/// Handles JSON serialization/deserialization
class PlayerModel extends Player {
  const PlayerModel({
    required super.playerId,
    required super.firstName,
    required super.lastName,
    required super.age,
    required super.dateOfBirth,
    required super.position,
    required super.team,
    required super.club,
    required super.region,
    required super.novaScore,
    required super.novaScoreTrend,
    required super.starRating,
    required super.disciplineScore,
    required super.profilePicture,
    required super.attributes,
    required super.badges,
    required super.followersCount,
    required super.totalMatches,
    required super.totalEvents,
    required super.lastActivity,
  });

  /// Convert JSON to PlayerModel
  factory PlayerModel.fromJson(Map<String, dynamic> json) {
    return PlayerModel(
      playerId: json['player_id'] as String,
      firstName: json['first_name'] as String,
      lastName: json['last_name'] as String,
      age: json['age'] as int,
      dateOfBirth: DateTime.parse(json['date_of_birth'] as String),
      position: json['position'] as String,
      team: json['team'] as String,
      club: json['club'] as String,
      region: json['region'] as String,
      novaScore: (json['nova_score'] as num).toDouble(),
      novaScoreTrend: (json['nova_score_trend'] as num).toDouble(),
      starRating: (json['star_rating'] as num).toDouble(),
      disciplineScore: json['discipline_score'] as int,
      profilePicture: json['profile_picture'] as String,
      attributes: PlayerAttributesModel.fromJson(
        json['attributes'] as Map<String, dynamic>,
      ),
      badges: (json['badges'] as List<dynamic>).cast<String>(),
      followersCount: json['followers_count'] as int,
      totalMatches: json['total_matches'] as int,
      totalEvents: json['total_events'] as int,
      lastActivity: DateTime.parse(json['last_activity'] as String),
    );
  }

  /// Convert PlayerModel to JSON
  Map<String, dynamic> toJson() {
    return {
      'player_id': playerId,
      'first_name': firstName,
      'last_name': lastName,
      'age': age,
      'date_of_birth': dateOfBirth.toIso8601String(),
      'position': position,
      'team': team,
      'club': club,
      'region': region,
      'nova_score': novaScore,
      'nova_score_trend': novaScoreTrend,
      'star_rating': starRating,
      'discipline_score': disciplineScore,
      'profile_picture': profilePicture,
      'attributes': (attributes as PlayerAttributesModel).toJson(),
      'badges': badges,
      'followers_count': followersCount,
      'total_matches': totalMatches,
      'total_events': totalEvents,
      'last_activity': lastActivity.toIso8601String(),
    };
  }

  /// Convert to domain entity
  Player toEntity() {
    return Player(
      playerId: playerId,
      firstName: firstName,
      lastName: lastName,
      age: age,
      dateOfBirth: dateOfBirth,
      position: position,
      team: team,
      club: club,
      region: region,
      novaScore: novaScore,
      novaScoreTrend: novaScoreTrend,
      starRating: starRating,
      disciplineScore: disciplineScore,
      profilePicture: profilePicture,
      attributes: attributes,
      badges: badges,
      followersCount: followersCount,
      totalMatches: totalMatches,
      totalEvents: totalEvents,
      lastActivity: lastActivity,
    );
  }
}

/// Player Attributes Model
class PlayerAttributesModel extends PlayerAttributes {
  const PlayerAttributesModel({
    required super.pace,
    required super.agility,
    required super.strength,
    required super.endurance,
    required super.positionSpecific,
  });

  /// Convert JSON to PlayerAttributesModel
  factory PlayerAttributesModel.fromJson(Map<String, dynamic> json) {
    // Extract physical attributes
    final pace = json['pace'] as int;
    final agility = json['agility'] as int;
    final strength = json['strength'] as int;
    final endurance = json['endurance'] as int;

    // Extract position-specific attributes (everything else)
    final positionSpecific = <String, int>{};
    json.forEach((key, value) {
      if (key != 'pace' &&
          key != 'agility' &&
          key != 'strength' &&
          key != 'endurance') {
        positionSpecific[key] = value as int;
      }
    });

    return PlayerAttributesModel(
      pace: pace,
      agility: agility,
      strength: strength,
      endurance: endurance,
      positionSpecific: positionSpecific,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'pace': pace,
      'agility': agility,
      'strength': strength,
      'endurance': endurance,
      ...positionSpecific,
    };
  }
}