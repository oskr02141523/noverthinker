import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/player.dart';
import '../../domain/repositories/agent_repository.dart';
import '../../../../injection_container.dart';

/// Watchlist State
class WatchlistState {
  final List<Player> players;
  final bool isLoading;
  final String? errorMessage;
  final Set<String> watchlistedIds;

  const WatchlistState({
    this.players = const [],
    this.isLoading = false,
    this.errorMessage,
    this.watchlistedIds = const {},
  });

  WatchlistState copyWith({
    List<Player>? players,
    bool? isLoading,
    String? errorMessage,
    Set<String>? watchlistedIds,
  }) {
    return WatchlistState(
      players: players ?? this.players,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      watchlistedIds: watchlistedIds ?? this.watchlistedIds,
    );
  }

  /// Check if player is in watchlist
  bool isInWatchlist(String playerId) {
    return watchlistedIds.contains(playerId);
  }
}

/// Watchlist Provider
class WatchlistNotifier extends StateNotifier<WatchlistState> {
  final AgentRepository repository;

  WatchlistNotifier(this.repository) : super(const WatchlistState()) {
    // Load initial watchlist
    loadWatchlist();
  }

  /// Load watchlist
  Future<void> loadWatchlist() async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    final result = await repository.getWatchlist();

    result.fold(
      (failure) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: failure.message,
        );
      },
      (players) {
        final ids = players.map((p) => p.playerId).toSet();
        state = state.copyWith(
          isLoading: false,
          players: players,
          watchlistedIds: ids,
          errorMessage: null,
        );
      },
    );
  }

  /// Add player to watchlist
  Future<bool> addToWatchlist(String playerId) async {
    final result = await repository.addToWatchlist(playerId);

    return result.fold(
      (failure) {
        state = state.copyWith(errorMessage: failure.message);
        return false;
      },
      (success) {
        if (success) {
          // Reload watchlist to update UI
          loadWatchlist();
        }
        return success;
      },
    );
  }

  /// Remove player from watchlist
  Future<bool> removeFromWatchlist(String playerId) async {
    final result = await repository.removeFromWatchlist(playerId);

    return result.fold(
      (failure) {
        state = state.copyWith(errorMessage: failure.message);
        return false;
      },
      (success) {
        if (success) {
          // Reload watchlist to update UI
          loadWatchlist();
        }
        return success;
      },
    );
  }

  /// Toggle watchlist status
  Future<bool> toggleWatchlist(String playerId) async {
    if (state.isInWatchlist(playerId)) {
      return await removeFromWatchlist(playerId);
    } else {
      return await addToWatchlist(playerId);
    }
  }
}

/// Watchlist Provider Definition
final watchlistProvider =
    StateNotifierProvider<WatchlistNotifier, WatchlistState>((ref) {
  return WatchlistNotifier(sl<AgentRepository>());
});