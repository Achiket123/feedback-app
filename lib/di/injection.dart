import 'package:get_it/get_it.dart';

import '../data/datasources/custom_field_local_datasource.dart';
import '../data/datasources/custom_field_local_datasource_impl.dart';
import '../data/datasources/feedback_local_datasource.dart';
import '../data/datasources/feedback_local_datasource_impl.dart';
import '../data/repositories/auth_repository_impl.dart';
import '../data/repositories/custom_field_repository_impl.dart';
import '../data/repositories/feedback_repository_impl.dart';
import '../domain/repositories/auth_repository.dart';
import '../domain/repositories/custom_field_repository.dart';
import '../domain/repositories/feedback_repository.dart';
import '../domain/usecases/delete_custom_field.dart';
import '../domain/usecases/export_feedback_csv.dart';
import '../domain/usecases/get_all_feedback.dart';
import '../domain/usecases/get_custom_fields.dart';
import '../domain/usecases/reorder_custom_fields.dart';
import '../domain/usecases/save_custom_field.dart';
import '../domain/usecases/sign_in_with_google.dart';
import '../domain/usecases/sign_out.dart';
import '../domain/usecases/submit_feedback.dart';
import '../presentation/bloc/auth/auth_bloc.dart';
import '../presentation/bloc/custom_fields/custom_fields_bloc.dart';
import '../presentation/bloc/feedback/feedback_bloc.dart';
import '../services/biometric_service.dart';
import '../services/database_service.dart';
import '../services/device_info_service.dart';
import '../services/export_service.dart';
import '../services/media_upload_service.dart';
import '../services/storage_service.dart';

final sl = GetIt.instance;

/// Registers every dependency. Call once from main() after the Firebase
/// availability check. Blocs are factories (a fresh instance per provider);
/// everything else is a lazy singleton.
Future<void> configureDependencies({
  required bool firebaseAvailable,
}) async {
  // Services
  sl.registerLazySingleton<DatabaseService>(() => DatabaseService());
  // Warm the database up now so the first screen never waits on creation.
  await sl<DatabaseService>().database;
  sl.registerLazySingleton<StorageService>(() => StorageService());
  sl.registerLazySingleton<MediaUploadService>(() => MediaUploadService());
  sl.registerLazySingleton<ExportService>(() => ExportService());
  sl.registerLazySingleton<BiometricService>(() => BiometricService());
  sl.registerLazySingleton<DeviceInfoService>(() => DeviceInfoService());

  // Data layer
  sl.registerLazySingleton<FeedbackLocalDataSource>(
    () => FeedbackLocalDataSourceImpl(sl<DatabaseService>()),
  );
  sl.registerLazySingleton<FeedbackRepository>(
    () => FeedbackRepositoryImpl(sl<FeedbackLocalDataSource>()),
  );
  sl.registerLazySingleton<CustomFieldLocalDataSource>(
    () => CustomFieldLocalDataSourceImpl(sl<DatabaseService>()),
  );
  sl.registerLazySingleton<CustomFieldRepository>(
    () => CustomFieldRepositoryImpl(sl<CustomFieldLocalDataSource>()),
  );
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(),
  );

  // Use cases
  sl.registerLazySingleton<SubmitFeedback>(
    () => SubmitFeedback(sl<FeedbackRepository>()),
  );
  sl.registerLazySingleton<GetAllFeedback>(
    () => GetAllFeedback(sl<FeedbackRepository>()),
  );
  sl.registerLazySingleton<ExportFeedbackCsv>(
    () => ExportFeedbackCsv(
      sl<FeedbackRepository>(),
      sl<CustomFieldRepository>(),
      sl<ExportService>(),
      sl<MediaUploadService>(),
    ),
  );
  sl.registerLazySingleton<GetCustomFields>(
    () => GetCustomFields(sl<CustomFieldRepository>()),
  );
  sl.registerLazySingleton<SaveCustomField>(
    () => SaveCustomField(sl<CustomFieldRepository>()),
  );
  sl.registerLazySingleton<DeleteCustomField>(
    () => DeleteCustomField(sl<CustomFieldRepository>()),
  );
  sl.registerLazySingleton<ReorderCustomFields>(
    () => ReorderCustomFields(sl<CustomFieldRepository>()),
  );
  sl.registerLazySingleton<SignInWithGoogle>(
    () => SignInWithGoogle(sl<AuthRepository>()),
  );
  sl.registerLazySingleton<SignOut>(() => SignOut(sl<AuthRepository>()));

  // Blocs
  sl.registerFactory<AuthBloc>(
    () => AuthBloc(
      signInWithGoogle: sl<SignInWithGoogle>(),
      signOut: sl<SignOut>(),
      authRepository: sl<AuthRepository>(),
    ),
  );
  sl.registerFactory<FeedbackBloc>(
    () => FeedbackBloc(
      submitFeedback: sl<SubmitFeedback>(),
      getAllFeedback: sl<GetAllFeedback>(),
      exportFeedbackCsv: sl<ExportFeedbackCsv>(),
      authRepository: sl<AuthRepository>(),
      deviceInfoService: sl<DeviceInfoService>(),
    ),
  );
  sl.registerFactory<CustomFieldsBloc>(
    () => CustomFieldsBloc(
      getCustomFields: sl<GetCustomFields>(),
      saveCustomField: sl<SaveCustomField>(),
      deleteCustomFieldUseCase: sl<DeleteCustomField>(),
      reorderCustomFieldsUseCase: sl<ReorderCustomFields>(),
    ),
  );
}
