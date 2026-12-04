import 'package:dio/dio.dart';

import 'dio_client.dart';
import 'jwt_auth_interceptor.dart';
import 'token_storage.dart';
import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/get_current_user.dart';
import '../../features/auth/domain/usecases/login_user.dart';
import '../../features/auth/domain/usecases/logout_user.dart';
import '../../features/auth/domain/usecases/register_user.dart';
import '../../features/tasks/data/datasources/task_remote_data_source.dart';
import '../../features/tasks/data/datasources/task_soap_data_source.dart';
import '../../features/tasks/data/repositories/task_repository_impl.dart';
import '../../features/tasks/domain/repositories/task_repository.dart';
import '../../features/tasks/domain/usecases/get_all_tasks.dart';
import '../../features/tasks/domain/usecases/get_task_by_id.dart';
import '../../features/tasks/domain/usecases/create_task.dart';
import '../../features/tasks/domain/usecases/update_task.dart';
import '../../features/tasks/domain/usecases/delete_task.dart';

class InjectionContainer {
  InjectionContainer._();

  static late final TokenStorage tokenStorage;
  static late final JwtAuthInterceptor jwtAuthInterceptor;
  static late final Dio dio;

  static late final AuthRemoteDataSource authRemoteDataSource;
  static late final AuthRepository authRepository;
  static late final LoginUser loginUser;
  static late final RegisterUser registerUser;
  static late final LogoutUser logoutUser;
  static late final GetCurrentUser getCurrentUser;

  static late final TaskRemoteDataSource taskRemoteDataSource;
  static late final TaskSoapDataSource taskSoapDataSource;
  static late final TaskRepository taskRepository;

  static late final GetAllTasks getAllTasks;
  static late final GetTaskById getTaskById;
  static late final CreateTask createTask;
  static late final UpdateTask updateTask;
  static late final DeleteTask deleteTask;

  static void init() {
    tokenStorage = TokenStorage();
    jwtAuthInterceptor = JwtAuthInterceptor(tokenStorage: tokenStorage);
    dio = DioClient.create(jwtAuthInterceptor: jwtAuthInterceptor);

    authRemoteDataSource = AuthRemoteDataSource(dio: dio);
    authRepository = AuthRepositoryImpl(
      remoteDataSource: authRemoteDataSource,
      tokenStorage: tokenStorage,
    );

    loginUser = LoginUser(authRepository);
    registerUser = RegisterUser(authRepository);
    logoutUser = LogoutUser(authRepository);
    getCurrentUser = GetCurrentUser(authRepository);

    taskRemoteDataSource = TaskRemoteDataSource(dio: dio);
    taskSoapDataSource = TaskSoapDataSource(dio: dio);

    taskRepository = TaskRepositoryImpl(
      remoteDataSource: taskRemoteDataSource,
    );

    getAllTasks = GetAllTasks(taskRepository);
    getTaskById = GetTaskById(taskRepository);
    createTask = CreateTask(taskRepository);
    updateTask = UpdateTask(taskRepository);
    deleteTask = DeleteTask(taskRepository);
  }
}