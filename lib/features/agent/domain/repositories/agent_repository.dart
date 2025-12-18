import 'package:dartz/dartz.dart';
import 'package:noverthinker/core/errors/failures.dart';
import '../entities/player.dart';
import '../entities/analytics.dart';

/// Agent Repository Contract
/// Defines all operations available for Agent features
abstract class AgentRepository {
  /// Get players for Radar feed (algorithmic discovery)
  /// 
  /// [filters] - Optional filters (position, age, novaScore range, etc.)
  /// Returns list of players or failure
  Future<Either<Failure, List<Player>>> getRadarPlayers({
    String? position,
    int? minAge,
    int? maxAge,
    double? minNovaScore,
    double? maxNovaScore,
    String? sortBy, // 'nova_score', 'recent_activity', 'trending'
    int limit = 20,
  });

  /// Search players with advanced filters (Discover tab)
  /// 
  /// [searchParams] - Complex search parameters
  /// Returns list of players or failure
  Future<Either<Failure, List<Player>>> searchPlayers({
    required Map<String, dynamic> searchParams,
  });

  /// Get player details by ID
  /// 
  /// [playerId] - Unique player identifier
  /// Returns player entity or failure
  Future<Either<Failure, Player>> getPlayerById(String playerId);

  /// Get complete analytics for a player (AGENT-ONLY)
  /// 
  /// [playerId] - Unique player identifier
  /// Returns analytics entity or failure
  Future<Either<Failure, PlayerAnalytics>> getPlayerAnalytics(String playerId);

  /// Add player to watchlist
  /// 
  /// [playerId] - Player to add
  /// Returns success status or failure
  Future<Either<Failure, bool>> addToWatchlist(String playerId);

  /// Remove player from watchlist
  /// 
  /// [playerId] - Player to remove
  /// Returns success status or failure
  Future<Either<Failure, bool>> removeFromWatchlist(String playerId);

  /// Get watchlist players
  /// 
  /// Returns list of watchlisted players or failure
  Future<Either<Failure, List<Player>>> getWatchlist();

  /// Check if player is in watchlist
  /// 
  /// [playerId] - Player to check
  /// Returns true if in watchlist, false otherwise
  Future<Either<Failure, bool>> isInWatchlist(String playerId);
}