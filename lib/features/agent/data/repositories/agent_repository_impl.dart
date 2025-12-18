import 'package:dartz/dartz.dart';
import 'package:noverthinker/core/errors/failures.dart';
import '../../domain/entities/player.dart';
import '../../domain/entities/analytics.dart';
import '../../domain/repositories/agent_repository.dart';
import '../datasources/agent_local_datasource.dart';

/// Agent Repository Implementation
/// Implements the domain repository contract using data sources
class AgentRepositoryImpl implements AgentRepository {
  final AgentLocalDataSource localDataSource;
  
  // In-memory watchlist for demo
  final Set<String> _watchlist = {};

  AgentRepositoryImpl({
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, List<Player>>> getRadarPlayers({
    String? position,
    int? minAge,
    int? maxAge,
    double? minNovaScore,
    double? maxNovaScore,
    String? sortBy,
    int limit = 20,
  }) async {
    try {
      final players = await localDataSource.getFilteredPlayers(
        position: position,
        minAge: minAge,
        maxAge: maxAge,
        minNovaScore: minNovaScore,
        maxNovaScore: maxNovaScore,
        sortBy: sortBy ?? 'nova_score',
        limit: limit,
      );

      // Convert models to entities
      final entities = players.map((model) => model.toEntity()).toList();
      
      return Right(entities);
    } catch (e) {
      return Left(CacheFailure('Failed to load players: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<Player>>> searchPlayers({
    required Map<String, dynamic> searchParams,
  }) async {
    try {
      // Extract search params
      final position = searchParams['position'] as String?;
      final minAge = searchParams['minAge'] as int?;
      final maxAge = searchParams['maxAge'] as int?;
      final minNovaScore = searchParams['minNovaScore'] as double?;
      final maxNovaScore = searchParams['maxNovaScore'] as double?;
      final sortBy = searchParams['sortBy'] as String?;
      final limit = searchParams['limit'] as int? ?? 20;

      return await getRadarPlayers(
        position: position,
        minAge: minAge,
        maxAge: maxAge,
        minNovaScore: minNovaScore,
        maxNovaScore: maxNovaScore,
        sortBy: sortBy,
        limit: limit,
      );
    } catch (e) {
      return Left(CacheFailure('Failed to search players: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Player>> getPlayerById(String playerId) async {
    try {
      final playerModel = await localDataSource.getPlayerById(playerId);
      return Right(playerModel.toEntity());
    } catch (e) {
      return Left(NotFoundFailure('Player not found: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, PlayerAnalytics>> getPlayerAnalytics(
      String playerId) async {
    try {
      // Get player first to verify it exists
      final playerResult = await getPlayerById(playerId);
      
      return playerResult.fold(
        (failure) => Left(failure),
        (player) {
          // Generate mock analytics based on player data
          final analytics = _generateMockAnalytics(player);
          return Right(analytics);
        },
      );
    } catch (e) {
      return Left(CacheFailure('Failed to get analytics: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, bool>> addToWatchlist(String playerId) async {
    try {
      _watchlist.add(playerId);
      return const Right(true);
    } catch (e) {
      return Left(CacheFailure('Failed to add to watchlist: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, bool>> removeFromWatchlist(String playerId) async {
    try {
      _watchlist.remove(playerId);
      return const Right(true);
    } catch (e) {
      return Left(
          CacheFailure('Failed to remove from watchlist: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<Player>>> getWatchlist() async {
    try {
      final allPlayers = await localDataSource.getPlayers();
      final watchlistedPlayers = allPlayers
          .where((player) => _watchlist.contains(player.playerId))
          .map((model) => model.toEntity())
          .toList();
      
      return Right(watchlistedPlayers);
    } catch (e) {
      return Left(CacheFailure('Failed to get watchlist: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, bool>> isInWatchlist(String playerId) async {
    try {
      return Right(_watchlist.contains(playerId));
    } catch (e) {
      return Left(CacheFailure('Failed to check watchlist: ${e.toString()}'));
    }
  }

  /// Generate mock analytics for demo
  /// In production, this would come from backend calculations
  PlayerAnalytics _generateMockAnalytics(Player player) {
    // Performance Panel (based on NovaScore)
    final performancePanel = PerformancePanel(
      overallScore: player.novaScore,
      matchScore: player.novaScore * 0.45 / 0.45, // Reverse engineer
      taskScore: player.novaScore * 0.25 / 0.25,
      videoScore: player.novaScore * 0.15 / 0.15,
      physicalScore: player.novaScore * 0.15 / 0.15,
    );

    // Consistency Panel (based on trend)
    final consistencyLevel = player.novaScoreTrend > 3
        ? ConsistencyLevel.high
        : player.novaScoreTrend > 0
            ? ConsistencyLevel.medium
            : ConsistencyLevel.low;
    
    final consistencyTrend = player.novaScoreTrend > 2
        ? ConsistencyTrend.improving
        : player.novaScoreTrend < -2
            ? ConsistencyTrend.declining
            : ConsistencyTrend.stable;

    final consistencyPanel = ConsistencyPanel(
      score: (player.novaScore * 0.9).round(),
      level: consistencyLevel,
      trend: consistencyTrend,
      avgWeeklyChange: player.novaScoreTrend.abs(),
    );

    // Work Rate Panel (based on discipline)
    final workRateLevel = player.disciplineScore >= 90
        ? WorkRateLevel.elite
        : player.disciplineScore >= 75
            ? WorkRateLevel.high
            : player.disciplineScore >= 60
                ? WorkRateLevel.medium
                : WorkRateLevel.low;

    final workRatePanel = WorkRatePanel(
      score: player.disciplineScore,
      level: workRateLevel,
      attendanceScore: (player.disciplineScore * 0.4).round(),
      taskCompletionScore: (player.disciplineScore * 0.3).round(),
      uploadFrequencyScore: (player.disciplineScore * 0.2).round(),
      disciplineScore: (player.disciplineScore * 0.1).round(),
    );

    // Risk Panel (AGENT-ONLY)
    final riskFactors = RiskFactors(
      consistency: consistencyLevel == ConsistencyLevel.high
          ? RiskFactorLevel.low
          : consistencyLevel == ConsistencyLevel.medium
              ? RiskFactorLevel.medium
              : RiskFactorLevel.high,
      discipline: player.disciplineScore >= 90
          ? RiskFactorLevel.low
          : player.disciplineScore >= 75
              ? RiskFactorLevel.medium
              : RiskFactorLevel.high,
      engagement: player.totalEvents > 50
          ? RiskFactorLevel.low
          : player.totalEvents > 30
              ? RiskFactorLevel.medium
              : RiskFactorLevel.high,
      availability: player.novaScoreTrend >= 0
          ? RiskFactorLevel.low
          : RiskFactorLevel.medium,
    );

    final riskIndex = riskFactors.totalIndex;
    final overallRisk = riskIndex <= 1
        ? RiskLevel.low
        : riskIndex <= 3
            ? RiskLevel.medium
            : RiskLevel.high;

    final riskPanel = RiskPanel(
      overallRisk: overallRisk,
      riskIndex: riskIndex,
      factors: riskFactors,
    );

    return PlayerAnalytics(
      playerId: player.playerId,
      performancePanel: performancePanel,
      consistencyPanel: consistencyPanel,
      workRatePanel: workRatePanel,
      riskPanel: riskPanel,
      calculatedAt: DateTime.now(),
    );
  }
}