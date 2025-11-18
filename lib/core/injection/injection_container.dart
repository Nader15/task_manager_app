import 'package:get_it/get_it.dart';
import '../../features/tasks/data/datasources/local/task_database.dart';
import '../../features/tasks/data/repositories/task_repository_impl.dart';
import '../../features/tasks/domain/repositories/task_repository.dart';
import '../../features/tasks/presentation/cubit/task_cubit.dart';

final sl = GetIt.instance; // Service Locator

Future<void> initializeDependencies() async {
  // Database - Singleton
  sl.registerLazySingleton<AppDatabase>(() => AppDatabase());

  // Repository - Singleton
  sl.registerLazySingleton<TaskRepository>(
        () => TaskRepositoryImpl(sl()),
  );

  // Cubit - Factory (new instance each time)
  sl.registerFactory<TaskCubit>(
        () => TaskCubit(sl()),
  );
}