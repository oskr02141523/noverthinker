import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/player.dart';
import '../../domain/entities/analytics.dart';
import '../../domain/repositories/agent_repository.dart';
import '../../../../injection_container.dart';

/// Player Profile State
class PlayerProfileState {
  final Player? player;
  final PlayerAnalytics? analytics;
  final bool isLoading;
  final bool isLoadingAnalytics;
  final String? errorMessage;

  const PlayerProfileState({
    this.player,
    this.analytics,
    this.isLoading = false,
    this.isLoadingAnalytics = false,
    this.errorMessage,
  });

  PlayerProfileState copyWith({
    Player? player,
    PlayerAnalytics? analytics,
    bool? isLoading,
    bool? isLoadingAnalytics,
    String? errorMessage,
  }) {
    return PlayerProfileState(
      player: player ?? this.player,
      analytics: analytics ?? this.analytics,
      isLoading: isLoading ?? this.isLoading,
      isLoadingAnalytics: isLoadingAnalytics ?? this.isLoadingAnalytics,
      errorMessage: errorMessage,
    );
  }
}

/// Player Profile Notifier
class PlayerProfileNotifier extends StateNotifier<PlayerProfileState> {
  final AgentRepository repository;

  PlayerProfileNotifier(this.repository) : super(const PlayerProfileState());

  /// Load player by ID
  Future<void> loadPlayer(String playerId) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    final result = await repository.getPlayerById(playerId);

    result.fold(
      (failure) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: failure.message,
        );
      },
      (player) {
        state = state.copyWith(
          isLoading: false,
          player: player,
          errorMessage: null,
        );
        
        // Load analytics after player is loaded
        loadAnalytics(playerId);
      },
    );
  }

  /// Load player analytics (AGENT-ONLY)
  Future<void> loadAnalytics(String playerId) async {
    state = state.copyWith(isLoadingAnalytics: true);

    final result = await repository.getPlayerAnalytics(playerId);

    result.fold(
      (failure) {
        state = state.copyWith(
          isLoadingAnalytics: false,
          errorMessage: failure.message,
        );
      },
      (analytics) {
        state = state.copyWith(
          isLoadingAnalytics: false,
          analytics: analytics,
        );
      },
    );
  }

  /// Refresh player data
  Future<void> refresh(String playerId) async {
    await loadPlayer(playerId);
  }
}

/// Player Profile Provider Definition
final playerProfileProvider =
    StateNotifierProvider<PlayerProfileNotifier, PlayerProfileState>((ref) {
  return PlayerProfileNotifier(sl<AgentRepository>());
});