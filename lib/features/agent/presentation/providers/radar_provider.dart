import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/player.dart';
import '../../domain/usecases/get_radar_players.dart';
import '../../../../injection_container.dart';

/// Radar State
class RadarState {
  final List<Player> players;
  final bool isLoading;
  final String? errorMessage;
  final RadarParams currentParams;

  const RadarState({
    this.players = const [],
    this.isLoading = false,
    this.errorMessage,
    required this.currentParams,
  });

  RadarState copyWith({
    List<Player>? players,
    bool? isLoading,
    String? errorMessage,
    RadarParams? currentParams,
  }) {
    return RadarState(
      players: players ?? this.players,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      currentParams: currentParams ?? this.currentParams,
    );
  }
}

/// Radar Provider
class RadarNotifier extends StateNotifier<RadarState> {
  final GetRadarPlayers getRadarPlayers;

  RadarNotifier(this.getRadarPlayers)
      : super(RadarState(currentParams: RadarParams.defaults())) {
    // Load initial data
    loadPlayers();
  }

  /// Load players with current parameters
  Future<void> loadPlayers() async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    final result = await getRadarPlayers(state.currentParams);

    result.fold(
      (failure) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: failure.message,
        );
      },
      (players) {
        state = state.copyWith(
          isLoading: false,
          players: players,
          errorMessage: null,
        );
      },
    );
  }

  /// Update filters and reload
  Future<void> updateFilters({
    String? position,
    int? minAge,
    int? maxAge,
    double? minNovaScore,
    double? maxNovaScore,
    String? sortBy,
  }) async {
    state = state.copyWith(
      currentParams: state.currentParams.copyWith(
        position: position,
        minAge: minAge,
        maxAge: maxAge,
        minNovaScore: minNovaScore,
        maxNovaScore: maxNovaScore,
        sortBy: sortBy,
      ),
    );

    await loadPlayers();
  }

  /// Clear all filters
  Future<void> clearFilters() async {
    state = state.copyWith(currentParams: RadarParams.defaults());
    await loadPlayers();
  }

  /// Sort players
  Future<void> sortBy(String sortBy) async {
    state = state.copyWith(
      currentParams: state.currentParams.copyWith(sortBy: sortBy),
    );
    await loadPlayers();
  }

  /// Filter by position
  Future<void> filterByPosition(String? position) async {
    state = state.copyWith(
      currentParams: state.currentParams.copyWith(position: position),
    );
    await loadPlayers();
  }

  /// Filter by NovaScore range
  Future<void> filterByNovaScore(double? min, double? max) async {
    state = state.copyWith(
      currentParams: state.currentParams.copyWith(
        minNovaScore: min,
        maxNovaScore: max,
      ),
    );
    await loadPlayers();
  }

  /// Filter by age range
  Future<void> filterByAge(int? min, int? max) async {
    state = state.copyWith(
      currentParams: state.currentParams.copyWith(
        minAge: min,
        maxAge: max,
      ),
    );
    await loadPlayers();
  }
}

/// Radar Provider Definition
final radarProvider = StateNotifierProvider<RadarNotifier, RadarState>((ref) {
  return RadarNotifier(sl<GetRadarPlayers>());
});