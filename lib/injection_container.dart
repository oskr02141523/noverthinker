import 'package:get_it/get_it.dart';
import 'features/agent/data/datasources/agent_local_datasource.dart';
import 'features/agent/data/repositories/agent_repository_impl.dart';
import 'features/agent/domain/repositories/agent_repository.dart';
import 'features/agent/domain/usecases/get_radar_players.dart';

final sl = GetIt.instance;

/// Initialize all dependencies
Future<void> init() async {
  // ============ Features - Agent ============
  
  // Use Cases
  sl.registerLazySingleton(() => GetRadarPlayers(sl()));
  
  // Repository
  sl.registerLazySingleton<AgentRepository>(
    () => AgentRepositoryImpl(
      localDataSource: sl(),
    ),
  );
  
  // Data Sources
  sl.registerLazySingleton<AgentLocalDataSource>(
    () => AgentLocalDataSourceImpl(),
  );
  
  // ============ Core ============
  // Add core dependencies here (network info, etc.)
  
  // ============ External ============
  // Add external dependencies here (dio, shared_preferences, etc.)
}