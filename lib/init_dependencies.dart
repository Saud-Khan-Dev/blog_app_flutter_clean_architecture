import 'package:blog_app/core/common/cubit/app_user/app_user_cubit.dart';
import 'package:blog_app/core/network/connection_checker.dart';
import 'package:blog_app/core/secrets/app_secret.dart';
import 'package:blog_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:blog_app/features/auth/data/repository/auth_repository_impl.dart';
import 'package:blog_app/features/auth/domain/respository/auth_repository.dart';
import 'package:blog_app/features/auth/domain/usecases/current_user.dart';
import 'package:blog_app/features/auth/domain/usecases/user_sign_in.dart';
import 'package:blog_app/features/auth/domain/usecases/user_sign_up.dart';
import 'package:blog_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:blog_app/features/blog/data/datasources/blog_remote_data_source.dart';
import 'package:blog_app/features/blog/data/repository/blog_repository_impl.dart';
import 'package:blog_app/features/blog/domain/repositories/blog_repository.dart';
import 'package:blog_app/features/blog/domain/usecases/get_all_blogs.dart';
import 'package:blog_app/features/blog/domain/usecases/upload_blog.dart';
import 'package:blog_app/features/blog/presentation/bloc/blog_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final seriveLocator = GetIt.instance;

Future<void> initDependencies() async {
  final supabase = await Supabase.initialize(
    url: AppSecret.supabaseUrl,
    anonKey: AppSecret.supabaseAnonKey,
  );

  // External dependencies
  seriveLocator.registerLazySingleton(
    () => supabase.client,
  );

  // Register InternetConnection FIRST
  seriveLocator.registerFactory(
    () => InternetConnection(),
  );

  // Then ConnectionChecker
  seriveLocator.registerFactory<ConnectionChecker>(
    () => ConnectionCheckerImp(
      internetConnection: seriveLocator(),
    ),
  );

  // Feature dependencies
  _initAuth();
  _initBlog();
}

void _initAuth() {
  seriveLocator.registerFactory<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(seriveLocator()),
  );

  seriveLocator.registerFactory<IAuthRepository>(
    () => AuthRepositoryImpl(seriveLocator(), seriveLocator()),
  );

  seriveLocator.registerFactory(() => UserSignUp(seriveLocator()));
  seriveLocator.registerFactory(() => UserSignIn(seriveLocator()));
  seriveLocator.registerLazySingleton(() => CurrentUser(seriveLocator()));
  seriveLocator.registerLazySingleton(() => AppUserCubit());

  seriveLocator.registerLazySingleton(
    () => AuthBloc(
      userSignUp: seriveLocator(),
      userSignIn: seriveLocator(),
      currentUser: seriveLocator(),
      appUserCubit: seriveLocator(),
    ),
  );
}

void _initBlog() {
  seriveLocator.registerFactory<BlogRemoteDataSource>(
    () => BlogRemoteDataSourceImp(supabaseClient: seriveLocator()),
  );
  seriveLocator.registerFactory<IBlogRepository>(
    () => BlogRepositoryImpl(
      blogRemoteDataSource: seriveLocator(),
      connectionChecker: seriveLocator(),
    ),
  );
  seriveLocator.registerFactory(() => UploadBlog(seriveLocator()));
  seriveLocator.registerFactory(() => GetAllBlogs(seriveLocator()));
  seriveLocator.registerLazySingleton(
    () => BlogBloc(uploadBlog: seriveLocator(), getAllBlogs: seriveLocator()),
  );
}
