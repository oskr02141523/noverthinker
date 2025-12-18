import 'package:dartz/dartz.dart';
import 'package:noverthinker/core/errors/failures.dart';
import '../entities/player.dart';
import '../repositories/agent_repository.dart';


/// Get Radar Players Use Case
/// Retrieves players for the Agent's Radar feed (algorithmic discovery)
class GetRadarPlayers {
  final AgentRepository repository;

  GetRadarPlayers(this.repository);

  /// Execute the use case
  /// 
  /// [params] - Optional parameters for filtering and sorting
  /// Returns list of players or failure
  Future<Either<Failure, List<Player>>> call(RadarParams params) async {
    return await repository.getRadarPlayers(
      position: params.position,
      minAge: params.minAge,
      maxAge: params.maxAge,
      minNovaScore: params.minNovaScore,
      maxNovaScore: params.maxNovaScore,
      sortBy: params.sortBy,
      limit: params.limit,
    );
  }
}

/// Parameters for GetRadarPlayers use case
class RadarParams {
  final String? position;
  final int? minAge;
  final int? maxAge;
  final double? minNovaScore;
  final double? maxNovaScore;
  final String sortBy; // 'nova_score', 'recent_activity', 'trending'
  final int limit;

  const RadarParams({
    this.position,
    this.minAge,
    this.maxAge,
    this.minNovaScore,
    this.maxNovaScore,
    this.sortBy = 'nova_score',
    this.limit = 20,
  });

  /// Default params (no filters, sorted by NovaScore)
  factory RadarParams.defaults() => const RadarParams();

  /// Copy with method for easy parameter updates
  RadarParams copyWith({
    String? position,
    int? minAge,
    int? maxAge,
    double? minNovaScore,
    double? maxNovaScore,
    String? sortBy,
    int? limit,
  }) {
    return RadarParams(
      position: position ?? this.position,
      minAge: minAge ?? this.minAge,
      maxAge: maxAge ?? this.maxAge,
      minNovaScore: minNovaScore ?? this.minNovaScore,
      maxNovaScore: maxNovaScore ?? this.maxNovaScore,
      sortBy: sortBy ?? this.sortBy,
      limit: limit ?? this.limit,
    );
  }
}