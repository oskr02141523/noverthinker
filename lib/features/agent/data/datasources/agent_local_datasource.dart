import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/player_model.dart';

/// Agent Local Data Source
/// Handles reading mock data from JSON file
abstract class AgentLocalDataSource {
  Future<List<PlayerModel>> getPlayers();
  Future<PlayerModel> getPlayerById(String playerId);
  
  /// Filter players by criteria
  Future<List<PlayerModel>> getFilteredPlayers({
    String? position,
    int? minAge,
    int? maxAge,
    double? minNovaScore,
    double? maxNovaScore,
    String sortBy = 'nova_score',
    int limit = 20,
  });
}

class AgentLocalDataSourceImpl implements AgentLocalDataSource {
  // Cache for loaded players
  List<PlayerModel>? _cachedPlayers;

  @override
  Future<List<PlayerModel>> getPlayers() async {
    // Return cached if available
    if (_cachedPlayers != null) {
      return _cachedPlayers!;
    }

    // Load from JSON file
    final String jsonString =
        await rootBundle.loadString('assets/mock_data/players.json');
    final Map<String, dynamic> jsonData = json.decode(jsonString);
    final List<dynamic> playersJson = jsonData['players'] as List<dynamic>;

    _cachedPlayers = playersJson
        .map((playerJson) =>
            PlayerModel.fromJson(playerJson as Map<String, dynamic>))
        .toList();

    return _cachedPlayers!;
  }

  @override
  Future<PlayerModel> getPlayerById(String playerId) async {
    final players = await getPlayers();
    
    try {
      return players.firstWhere((player) => player.playerId == playerId);
    } catch (e) {
      throw Exception('Player not found with id: $playerId');
    }
  }

  @override
  Future<List<PlayerModel>> getFilteredPlayers({
    String? position,
    int? minAge,
    int? maxAge,
    double? minNovaScore,
    double? maxNovaScore,
    String sortBy = 'nova_score',
    int limit = 20,
  }) async {
    var players = await getPlayers();

    // Apply filters
    if (position != null) {
      players = players.where((p) => p.position == position).toList();
    }

    if (minAge != null) {
      players = players.where((p) => p.age >= minAge).toList();
    }

    if (maxAge != null) {
      players = players.where((p) => p.age <= maxAge).toList();
    }

    if (minNovaScore != null) {
      players = players.where((p) => p.novaScore >= minNovaScore).toList();
    }

    if (maxNovaScore != null) {
      players = players.where((p) => p.novaScore <= maxNovaScore).toList();
    }

    // Apply sorting
    switch (sortBy) {
      case 'nova_score':
        players.sort((a, b) => b.novaScore.compareTo(a.novaScore));
        break;
      case 'recent_activity':
        players.sort((a, b) => b.lastActivity.compareTo(a.lastActivity));
        break;
      case 'trending':
        players.sort((a, b) => b.novaScoreTrend.compareTo(a.novaScoreTrend));
        break;
      default:
        players.sort((a, b) => b.novaScore.compareTo(a.novaScore));
    }

    // Apply limit
    return players.take(limit).toList();
  }

  /// Clear cache (useful for testing)
  void clearCache() {
    _cachedPlayers = null;
  }
}