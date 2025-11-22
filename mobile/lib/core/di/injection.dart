import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:dio/dio.dart';

import '../network/api_client.dart';
import '../storage/secure_storage.dart';
import '../storage/preferences_storage.dart';
import '../tokens/token_manager.dart';
import '../../data/api_services/auth_api_service.dart';
import '../../data/api_services/school_api_service.dart';
import '../../data/api_services/school_api_service_manual.dart';
import '../../data/api_services/people_api_service.dart';
import '../../data/api_services/people_api_service_manual.dart';
import '../../data/api_services/review_api_service.dart';
import '../../data/api_services/survey_api_service.dart';
import '../../data/api_services/subscription_api_service.dart';
import '../../data/api_services/device_api_service.dart';
import '../../data/api_services/deep_link_api_service.dart';
import '../../data/api_services/notification_api_service.dart';
import '../../data/api_services/admin_api_service.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/dashboard/presentation/bloc/dashboard_bloc.dart';
import '../../features/schools/presentation/bloc/school_bloc.dart';
import '../../features/people/presentation/bloc/people_bloc.dart';
import '../../features/surveys/presentation/bloc/survey_bloc.dart';
import '../../features/subscriptions/presentation/bloc/subscription_bloc.dart';
import '../../features/devices/presentation/bloc/device_bloc.dart';
import '../../features/admin/presentation/bloc/admin_bloc.dart';
import '../../features/notifications/presentation/bloc/notifications_bloc.dart';
import '../../data/api_services/survey_api_service_manual.dart';
import '../../core/network/network_info.dart';
import '../../features/schools/data/datasources/school_remote_datasource.dart';
import '../../features/schools/data/datasources/school_local_datasource.dart';
import '../../features/schools/data/repositories/school_repository_impl.dart';
import '../../features/schools/domain/repositories/school_repository.dart';
import '../../features/schools/domain/usecases/get_school_detail_usecase.dart';
import '../../features/schools/domain/usecases/get_nearby_schools_usecase.dart';
import '../../features/schools/domain/usecases/search_schools_usecase.dart';
import '../../features/schools/domain/usecases/claim_school_usecase.dart';
import '../../features/schools/domain/usecases/toggle_follow_school_usecase.dart';
import '../../features/schools/domain/usecases/check_follow_status_usecase.dart';
import '../../features/schools/domain/usecases/update_school_profile_usecase.dart';
import '../../features/schools/domain/usecases/upload_school_image_usecase.dart';
import '../../features/schools/domain/usecases/get_school_gallery_usecase.dart';
import '../../features/schools/domain/usecases/remove_school_image_usecase.dart';
import '../../features/schools/domain/usecases/get_followed_schools_usecase.dart';
import '../../features/schools_admin/data/datasources/school_admin_remote_datasource.dart';
import '../../features/analytics/data/datasources/analytics_remote_datasource.dart';
import '../../features/analytics/data/repositories/analytics_repository_impl.dart';
import '../../features/analytics/domain/repositories/analytics_repository.dart';
import '../../features/analytics/domain/usecases/get_school_analytics_usecase.dart';
import '../../features/analytics/presentation/bloc/analytics_bloc.dart';
import '../../features/schools_admin/data/repositories/school_admin_repository_impl.dart';
import '../../features/schools_admin/domain/repositories/school_admin_repository.dart';
import '../../features/schools_admin/domain/usecases/get_school_admin_dashboard_usecase.dart';
import '../../features/schools_admin/presentation/bloc/school_admin_bloc.dart';
import '../../features/reviews/data/datasources/review_remote_datasource.dart';
import '../../features/reviews/data/repositories/review_repository_impl.dart';
import '../../features/reviews/domain/repositories/review_repository.dart';
import '../../features/reviews/domain/usecases/submit_anonymous_review_usecase.dart';
import '../../features/reviews/domain/usecases/unlock_review_usecase.dart';
import '../../features/reviews/domain/usecases/reply_to_review_usecase.dart';
import '../../features/admin/domain/usecases/moderate_review_usecase.dart';
import '../../features/admin/domain/usecases/create_school_usecase.dart';
import '../../features/admin/domain/usecases/generate_report_usecase.dart';
import '../../features/admin/domain/usecases/export_report_usecase.dart';
import '../../features/reviews/presentation/bloc/review_bloc.dart';
import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/login_usecase.dart';
import '../../features/auth/domain/usecases/register_usecase.dart';
import '../../features/auth/domain/usecases/logout_usecase.dart';
import '../../features/auth/domain/usecases/check_auth_status_usecase.dart';
import '../../features/auth/domain/usecases/verify_email_usecase.dart';
import '../../features/auth/domain/usecases/forgot_password_usecase.dart';
import '../../features/auth/domain/usecases/reset_password_usecase.dart';
import '../../features/people/data/datasources/person_remote_datasource.dart';
import '../../features/people/data/repositories/person_repository_impl.dart';
import '../../features/people/domain/repositories/person_repository.dart';
import '../../features/people/domain/usecases/get_person_detail_usecase.dart';
import '../../features/people/domain/usecases/search_people_usecase.dart';
import '../../features/people/domain/usecases/create_person_usecase.dart';
import '../../features/people/domain/usecases/update_person_usecase.dart';
import '../../features/people/domain/usecases/delete_person_usecase.dart';
import '../../features/subscriptions/data/datasources/subscription_remote_datasource.dart';
import '../../features/subscriptions/data/repositories/subscription_repository_impl.dart';
import '../../features/subscriptions/domain/repositories/subscription_repository.dart';
import '../../features/subscriptions/domain/usecases/get_subscription_plans_usecase.dart';
import '../../features/subscriptions/domain/usecases/subscribe_usecase.dart';
import '../../features/subscriptions/domain/usecases/cancel_subscription_usecase.dart';
import '../../features/surveys/data/datasources/survey_remote_datasource.dart';
import '../../features/surveys/data/repositories/survey_repository_impl.dart';
import '../../features/surveys/domain/repositories/survey_repository.dart';
import '../../features/surveys/domain/usecases/create_survey_usecase.dart';
import '../../features/surveys/domain/usecases/submit_survey_response_usecase.dart';
import '../../features/surveys/domain/usecases/get_survey_responses_usecase.dart';
import '../../features/devices/data/datasources/device_remote_datasource.dart';
import '../../features/devices/data/repositories/device_repository_impl.dart';
import '../../features/devices/domain/repositories/device_repository.dart';
import '../../features/devices/domain/usecases/register_device_usecase.dart';
import '../../features/notifications/data/datasources/notification_remote_datasource.dart';
import '../../features/notifications/data/repositories/notification_repository_impl.dart';
import '../../features/notifications/domain/repositories/notification_repository.dart';
import '../../features/notifications/domain/usecases/get_notifications_usecase.dart';
import '../../features/admin/data/datasources/admin_remote_datasource.dart';
import '../../features/admin/data/repositories/admin_repository_impl.dart';
import '../../features/admin/domain/repositories/admin_repository.dart';
import '../../features/admin/domain/usecases/moderate_item_usecase.dart';
import '../../features/dashboard/domain/repositories/dashboard_repository.dart';
import '../../features/dashboard/data/repositories/dashboard_repository_impl.dart';
import '../../features/dashboard/domain/usecases/get_dashboard_data_usecase.dart';
import '../../features/auth/presentation/bloc/onboarding_bloc.dart';
import '../../features/reviews/domain/usecases/get_reviews_usecase.dart';
import '../../features/reviews/presentation/bloc/school_reviews_bloc.dart';
import '../../features/subscriptions/presentation/bloc/payment_bloc.dart';
import '../../data/api_services/profile_api_service.dart';
import '../../features/profile/data/datasources/profile_remote_datasource.dart';
import '../../features/profile/data/repositories/profile_repository_impl.dart';
import '../../features/profile/domain/repositories/profile_repository.dart';
import '../../features/profile/domain/usecases/get_profile_usecase.dart';
import '../../features/profile/domain/usecases/update_profile_usecase.dart';
import '../../features/profile/domain/usecases/change_password_usecase.dart';
import '../../features/profile/domain/usecases/get_notification_preferences_usecase.dart';
import '../../features/profile/domain/usecases/update_notification_preferences_usecase.dart';
import '../../features/profile/presentation/bloc/profile_bloc.dart';
import '../../data/api_services/app_config_api_service.dart';
import '../../features/app_config/data/datasources/app_config_remote_datasource.dart';
import '../../features/app_config/data/repositories/app_config_repository_impl.dart';
import '../../features/app_config/domain/repositories/app_config_repository.dart';
import '../../features/app_config/domain/usecases/get_app_config_usecase.dart';
import '../../features/app_config/presentation/bloc/app_config_bloc.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

final getIt = GetIt.instance;

Future<void> configureDependencies() async {
  // Skip if already configured (idempotent) - check if SharedPreferences is registered
  if (getIt.isRegistered<SharedPreferences>()) {
    return;
  }

  // Register core dependencies
  final sharedPreferences = await SharedPreferences.getInstance();
  getIt.registerSingleton<SharedPreferences>(sharedPreferences);

  getIt.registerSingleton<FlutterSecureStorage>(
    const FlutterSecureStorage(),
  );

  // Register storage
  getIt.registerLazySingleton<SecureStorage>(
    () => SecureStorageImpl(getIt<FlutterSecureStorage>()),
  );

  getIt.registerLazySingleton<PreferencesStorage>(
    () => PreferencesStorageImpl(getIt<SharedPreferences>()),
  );

  // Register token manager
  getIt.registerLazySingleton<TokenManager>(
    () => TokenManagerImpl(getIt<SecureStorage>()),
  );

  // Register Dio instance
  // Use production backend URL: https://scoovapro-production.up.railway.app/api/v1
  getIt.registerLazySingleton<Dio>(
    () => Dio(BaseOptions(
      baseUrl: 'https://scoovapro-production.up.railway.app/api/v1',
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
    )),
  );

  // Register API client
  getIt.registerLazySingleton<ApiClient>(
    () => ApiClientImpl(getIt<TokenManager>()),
  );

  // Register API services
  getIt.registerLazySingleton<AuthAPI>(
    () => AuthAPI(getIt<Dio>()),
  );

  getIt.registerLazySingleton<SchoolAPI>(
    () => SchoolAPI(getIt<Dio>()),
  );

  getIt.registerLazySingleton<PeopleAPI>(
    () => PeopleAPI(getIt<Dio>()),
  );

  getIt.registerLazySingleton<ReviewAPI>(
    () => ReviewAPI(getIt<Dio>()),
  );

  getIt.registerLazySingleton<SurveyAPI>(
    () => SurveyAPI(getIt<Dio>()),
  );

  // Register manual survey API for file uploads
  getIt.registerLazySingleton<SurveyAPIManual>(
    () => SurveyAPIManual(getIt<TokenManager>()),
  );

  getIt.registerLazySingleton<SubscriptionAPI>(
    () => SubscriptionAPI(getIt<Dio>()),
  );

  getIt.registerLazySingleton<DeviceAPI>(
    () => DeviceAPI(getIt<Dio>()),
  );

  getIt.registerLazySingleton<DeepLinkAPI>(
    () => DeepLinkAPI(getIt<Dio>()),
  );

  getIt.registerLazySingleton<NotificationAPI>(
    () => NotificationAPI(getIt<Dio>()),
  );

  getIt.registerLazySingleton<AdminAPI>(
    () => AdminAPI(getIt<Dio>()),
  );

  getIt.registerLazySingleton<AppConfigAPI>(
    () => AppConfigAPI(getIt<Dio>()),
  );

  // Register Network Info
  getIt.registerLazySingleton<Connectivity>(
    () => Connectivity(),
  );

  getIt.registerLazySingleton<NetworkInfo>(
    () => NetworkInfoImpl(getIt<Connectivity>()),
  );

  // Register Schools Feature (Clean Architecture)
  getIt.registerLazySingleton<SchoolAPIManual>(
    () => SchoolAPIManual(getIt<TokenManager>()),
  );

  getIt.registerLazySingleton<SchoolRemoteDataSource>(
    () => SchoolRemoteDataSourceImpl(
      getIt<SchoolAPI>(),
      getIt<SchoolAPIManual>(),
    ),
  );

  getIt.registerLazySingleton<SchoolLocalDataSource>(
    () => SchoolLocalDataSourceImpl(),
  );

  getIt.registerLazySingleton<SchoolRepository>(
    () => SchoolRepositoryImpl(
      remoteDataSource: getIt<SchoolRemoteDataSource>(),
      localDataSource: getIt<SchoolLocalDataSource>(),
      networkInfo: getIt<NetworkInfo>(),
    ),
  );

  getIt.registerLazySingleton<GetSchoolDetailUseCase>(
    () => GetSchoolDetailUseCase(getIt<SchoolRepository>()),
  );

  getIt.registerLazySingleton<GetNearbySchoolsUseCase>(
    () => GetNearbySchoolsUseCase(getIt<SchoolRepository>()),
  );

  getIt.registerLazySingleton<SearchSchoolsUseCase>(
    () => SearchSchoolsUseCase(getIt<SchoolRepository>()),
  );

  getIt.registerLazySingleton<ClaimSchoolUseCase>(
    () => ClaimSchoolUseCase(getIt<SchoolRepository>()),
  );

  getIt.registerLazySingleton<ToggleFollowSchoolUseCase>(
    () => ToggleFollowSchoolUseCase(getIt<SchoolRepository>()),
  );

  getIt.registerLazySingleton<CheckFollowStatusUseCase>(
    () => CheckFollowStatusUseCase(getIt<SchoolRepository>()),
  );

  getIt.registerLazySingleton<UpdateSchoolProfileUseCase>(
    () => UpdateSchoolProfileUseCase(getIt<SchoolRepository>()),
  );

  getIt.registerLazySingleton<UploadSchoolImageUseCase>(
    () => UploadSchoolImageUseCase(getIt<SchoolRepository>()),
  );

  getIt.registerLazySingleton<GetSchoolGalleryUseCase>(
    () => GetSchoolGalleryUseCase(getIt<SchoolRepository>()),
  );

  getIt.registerLazySingleton<RemoveSchoolImageUseCase>(
    () => RemoveSchoolImageUseCase(getIt<SchoolRepository>()),
  );

  getIt.registerLazySingleton<GetFollowedSchoolsUseCase>(
    () => GetFollowedSchoolsUseCase(getIt<SchoolRepository>()),
  );

  // Register Analytics Feature (Clean Architecture)
  getIt.registerLazySingleton<AnalyticsRemoteDataSource>(
    () => AnalyticsRemoteDataSourceImpl(
      schoolApi: getIt<SchoolAPI>(),
      reviewApi: getIt<ReviewAPI>(),
    ),
  );

  getIt.registerLazySingleton<AnalyticsRepository>(
    () => AnalyticsRepositoryImpl(
      remoteDataSource: getIt<AnalyticsRemoteDataSource>(),
      networkInfo: getIt<NetworkInfo>(),
    ),
  );

  getIt.registerLazySingleton<GetSchoolAnalyticsUseCase>(
    () => GetSchoolAnalyticsUseCase(getIt<AnalyticsRepository>()),
  );

  getIt.registerFactory<AnalyticsBloc>(
    () => AnalyticsBloc(
      getSchoolAnalyticsUseCase: getIt<GetSchoolAnalyticsUseCase>(),
    ),
  );

  // Register Reviews Feature (Clean Architecture)
  getIt.registerLazySingleton<ReviewRemoteDataSource>(
    () => ReviewRemoteDataSourceImpl(getIt<ReviewAPI>()),
  );

  getIt.registerLazySingleton<ReviewRepository>(
    () => ReviewRepositoryImpl(
      remoteDataSource: getIt<ReviewRemoteDataSource>(),
      networkInfo: getIt<NetworkInfo>(),
    ),
  );

  getIt.registerLazySingleton<SubmitAnonymousReviewUseCase>(
    () => SubmitAnonymousReviewUseCase(getIt<ReviewRepository>()),
  );

  getIt.registerLazySingleton<GetReviewsUseCase>(
    () => GetReviewsUseCase(getIt<ReviewRepository>()),
  );

  // Register Auth Feature (Clean Architecture)
  getIt.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(
      getIt<AuthAPI>(),
      getIt<ProfileAPI>(),
      getIt<TokenManager>(),
    ),
  );

  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: getIt<AuthRemoteDataSource>(),
      networkInfo: getIt<NetworkInfo>(),
    ),
  );

  getIt.registerLazySingleton<LoginUseCase>(
    () => LoginUseCase(getIt<AuthRepository>()),
  );

  getIt.registerLazySingleton<RegisterUseCase>(
    () => RegisterUseCase(getIt<AuthRepository>()),
  );

  getIt.registerLazySingleton<LogoutUseCase>(
    () => LogoutUseCase(getIt<AuthRepository>()),
  );

  getIt.registerLazySingleton<CheckAuthStatusUseCase>(
    () => CheckAuthStatusUseCase(getIt<AuthRepository>()),
  );

  getIt.registerLazySingleton<VerifyEmailUseCase>(
    () => VerifyEmailUseCase(getIt<AuthRepository>()),
  );

  getIt.registerLazySingleton<ForgotPasswordUseCase>(
    () => ForgotPasswordUseCase(getIt<AuthRepository>()),
  );

  getIt.registerLazySingleton<ResetPasswordUseCase>(
    () => ResetPasswordUseCase(getIt<AuthRepository>()),
  );

  // Register BLoCs
  getIt.registerFactory<AuthBloc>(
    () => AuthBloc(
      loginUseCase: getIt<LoginUseCase>(),
      registerUseCase: getIt<RegisterUseCase>(),
      logoutUseCase: getIt<LogoutUseCase>(),
      checkAuthStatusUseCase: getIt<CheckAuthStatusUseCase>(),
      verifyEmailUseCase: getIt<VerifyEmailUseCase>(),
      forgotPasswordUseCase: getIt<ForgotPasswordUseCase>(),
      resetPasswordUseCase: getIt<ResetPasswordUseCase>(),
    ),
  );

  // Register Dashboard Feature (Clean Architecture)
  getIt.registerLazySingleton<DashboardRepository>(
    () => DashboardRepositoryImpl(
      schoolRepository: getIt<SchoolRepository>(),
      personRepository: getIt<PersonRepository>(),
      networkInfo: getIt<NetworkInfo>(),
    ),
  );

  getIt.registerLazySingleton<GetDashboardDataUseCase>(
    () => GetDashboardDataUseCase(getIt<DashboardRepository>()),
  );

  getIt.registerFactory<DashboardBloc>(
    () => DashboardBloc(
      getDashboardDataUseCase: getIt<GetDashboardDataUseCase>(),
    ),
  );

  getIt.registerFactory<OnboardingBloc>(
    () => OnboardingBloc(),
  );

  getIt.registerFactory<SchoolBloc>(
    () => SchoolBloc(
      getSchoolDetailUseCase: getIt<GetSchoolDetailUseCase>(),
      getNearbySchoolsUseCase: getIt<GetNearbySchoolsUseCase>(),
      searchSchoolsUseCase: getIt<SearchSchoolsUseCase>(),
      claimSchoolUseCase: getIt<ClaimSchoolUseCase>(),
      toggleFollowSchoolUseCase: getIt<ToggleFollowSchoolUseCase>(),
      checkFollowStatusUseCase: getIt<CheckFollowStatusUseCase>(),
      updateSchoolProfileUseCase: getIt<UpdateSchoolProfileUseCase>(),
      uploadSchoolImageUseCase: getIt<UploadSchoolImageUseCase>(),
      getSchoolGalleryUseCase: getIt<GetSchoolGalleryUseCase>(),
      removeSchoolImageUseCase: getIt<RemoveSchoolImageUseCase>(),
      getFollowedSchoolsUseCase: getIt<GetFollowedSchoolsUseCase>(),
      createSchoolUseCase: getIt<CreateSchoolUseCase>(),
    ),
  );

  getIt.registerLazySingleton<UnlockReviewUseCase>(
    () => UnlockReviewUseCase(getIt<ReviewRepository>()),
  );

  getIt.registerLazySingleton<ReplyToReviewUseCase>(
    () => ReplyToReviewUseCase(getIt<ReviewRepository>()),
  );

  getIt.registerLazySingleton<ModerateReviewUseCase>(
    () => ModerateReviewUseCase(getIt<ReviewRepository>()),
  );

  getIt.registerLazySingleton<GenerateReportUseCase>(
    () => GenerateReportUseCase(getIt<AdminRepository>()),
  );

  getIt.registerLazySingleton<ExportReportUseCase>(
    () => ExportReportUseCase(getIt<AdminRepository>()),
  );

  getIt.registerFactory<ReviewBloc>(
    () => ReviewBloc(
      submitReviewUseCase: getIt<SubmitAnonymousReviewUseCase>(),
      getReviewsUseCase: getIt<GetReviewsUseCase>(),
      unlockReviewUseCase: getIt<UnlockReviewUseCase>(),
      replyToReviewUseCase: getIt<ReplyToReviewUseCase>(),
      moderateReviewUseCase: getIt<ModerateReviewUseCase>(),
      reviewRepository: getIt<ReviewRepository>(),
    ),
  );

  getIt.registerFactory<SchoolReviewsBloc>(
    () => SchoolReviewsBloc(
      getReviewsUseCase: getIt<GetReviewsUseCase>(),
    ),
  );

  // Register People Feature (Clean Architecture)
  getIt.registerLazySingleton<PeopleAPIManual>(
    () => PeopleAPIManual(getIt<TokenManager>()),
  );

  getIt.registerLazySingleton<PersonRemoteDataSource>(
    () => PersonRemoteDataSourceImpl(
      getIt<PeopleAPI>(),
      getIt<PeopleAPIManual>(),
    ),
  );

  getIt.registerLazySingleton<PersonRepository>(
    () => PersonRepositoryImpl(
      remoteDataSource: getIt<PersonRemoteDataSource>(),
      networkInfo: getIt<NetworkInfo>(),
    ),
  );

  getIt.registerLazySingleton<GetPersonDetailUseCase>(
    () => GetPersonDetailUseCase(getIt<PersonRepository>()),
  );

  getIt.registerLazySingleton<SearchPeopleUseCase>(
    () => SearchPeopleUseCase(getIt<PersonRepository>()),
  );

  getIt.registerLazySingleton<CreatePersonUseCase>(
    () => CreatePersonUseCase(getIt<PersonRepository>()),
  );

  getIt.registerLazySingleton<UpdatePersonUseCase>(
    () => UpdatePersonUseCase(getIt<PersonRepository>()),
  );

  getIt.registerLazySingleton<DeletePersonUseCase>(
    () => DeletePersonUseCase(getIt<PersonRepository>()),
  );

  getIt.registerFactory<PeopleBloc>(
    () => PeopleBloc(
      getPersonDetailUseCase: getIt<GetPersonDetailUseCase>(),
      createPersonUseCase: getIt<CreatePersonUseCase>(),
      searchPeopleUseCase: getIt<SearchPeopleUseCase>(),
      updatePersonUseCase: getIt<UpdatePersonUseCase>(),
      deletePersonUseCase: getIt<DeletePersonUseCase>(),
      repository: getIt<PersonRepository>(),
    ),
  );

  // Register Subscriptions Feature (Clean Architecture)
  getIt.registerLazySingleton<SubscriptionRemoteDataSource>(
    () => SubscriptionRemoteDataSourceImpl(getIt<SubscriptionAPI>()),
  );

  getIt.registerLazySingleton<SubscriptionRepository>(
    () => SubscriptionRepositoryImpl(
      remoteDataSource: getIt<SubscriptionRemoteDataSource>(),
      networkInfo: getIt<NetworkInfo>(),
    ),
  );

  getIt.registerLazySingleton<GetSubscriptionPlansUseCase>(
    () => GetSubscriptionPlansUseCase(getIt<SubscriptionRepository>()),
  );

  getIt.registerLazySingleton<SubscribeUseCase>(
    () => SubscribeUseCase(getIt<SubscriptionRepository>()),
  );

  getIt.registerLazySingleton<CancelSubscriptionUseCase>(
    () => CancelSubscriptionUseCase(getIt<SubscriptionRepository>()),
  );

  getIt.registerFactory<SubscriptionBloc>(
    () => SubscriptionBloc(
      getPlansUseCase: getIt<GetSubscriptionPlansUseCase>(),
      subscribeUseCase: getIt<SubscribeUseCase>(),
      cancelSubscriptionUseCase: getIt<CancelSubscriptionUseCase>(),
      repository: getIt<SubscriptionRepository>(),
    ),
  );

  getIt.registerFactory<PaymentBloc>(
    () => PaymentBloc(
      subscribeUseCase: getIt<SubscribeUseCase>(),
    ),
  );

  // Register Surveys Feature (Clean Architecture)
  getIt.registerLazySingleton<SurveyRemoteDataSource>(
    () => SurveyRemoteDataSourceImpl(
      getIt<SurveyAPI>(),
      getIt<SurveyAPIManual>(),
    ),
  );

  getIt.registerLazySingleton<SurveyRepository>(
    () => SurveyRepositoryImpl(
      remoteDataSource: getIt<SurveyRemoteDataSource>(),
      networkInfo: getIt<NetworkInfo>(),
    ),
  );

  getIt.registerLazySingleton<CreateSurveyUseCase>(
    () => CreateSurveyUseCase(getIt<SurveyRepository>()),
  );

  getIt.registerLazySingleton<SubmitSurveyResponseUseCase>(
    () => SubmitSurveyResponseUseCase(getIt<SurveyRepository>()),
  );

  getIt.registerLazySingleton<GetSurveyResponsesUseCase>(
    () => GetSurveyResponsesUseCase(getIt<SurveyRepository>()),
  );

  getIt.registerFactory<SurveyBloc>(
    () => SurveyBloc(
      createSurveyUseCase: getIt<CreateSurveyUseCase>(),
      submitResponseUseCase: getIt<SubmitSurveyResponseUseCase>(),
      getSurveyResponsesUseCase: getIt<GetSurveyResponsesUseCase>(),
      repository: getIt<SurveyRepository>(),
    ),
  );

  // Register Devices Feature (Clean Architecture)
  getIt.registerLazySingleton<DeviceRemoteDataSource>(
    () => DeviceRemoteDataSourceImpl(getIt<DeviceAPI>()),
  );

  getIt.registerLazySingleton<DeviceRepository>(
    () => DeviceRepositoryImpl(
      remoteDataSource: getIt<DeviceRemoteDataSource>(),
      networkInfo: getIt<NetworkInfo>(),
    ),
  );

  getIt.registerLazySingleton<RegisterDeviceUseCase>(
    () => RegisterDeviceUseCase(getIt<DeviceRepository>()),
  );

  getIt.registerFactory<DeviceBloc>(
    () => DeviceBloc(
      registerDeviceUseCase: getIt<RegisterDeviceUseCase>(),
      repository: getIt<DeviceRepository>(),
    ),
  );

  // Register Notifications Feature (Clean Architecture)
  getIt.registerLazySingleton<NotificationRemoteDataSource>(
    () => NotificationRemoteDataSourceImpl(getIt<NotificationAPI>()),
  );

  getIt.registerLazySingleton<NotificationRepository>(
    () => NotificationRepositoryImpl(
      remoteDataSource: getIt<NotificationRemoteDataSource>(),
      networkInfo: getIt<NetworkInfo>(),
    ),
  );

  getIt.registerLazySingleton<GetNotificationsUseCase>(
    () => GetNotificationsUseCase(getIt<NotificationRepository>()),
  );

  getIt.registerFactory<NotificationsBloc>(
    () => NotificationsBloc(
      getNotificationsUseCase: getIt<GetNotificationsUseCase>(),
      repository: getIt<NotificationRepository>(),
    ),
  );

  // Register Admin Feature (Clean Architecture)
  getIt.registerLazySingleton<AdminRemoteDataSource>(
    () => AdminRemoteDataSourceImpl(getIt<AdminAPI>()),
  );

  getIt.registerLazySingleton<AdminRepository>(
    () => AdminRepositoryImpl(
      remoteDataSource: getIt<AdminRemoteDataSource>(),
      networkInfo: getIt<NetworkInfo>(),
    ),
  );

  getIt.registerLazySingleton<ModerateItemUseCase>(
    () => ModerateItemUseCase(getIt<AdminRepository>()),
  );

  getIt.registerFactory<AdminBloc>(
    () => AdminBloc(
      moderateItemUseCase: getIt<ModerateItemUseCase>(),
      generateReportUseCase: getIt<GenerateReportUseCase>(),
      exportReportUseCase: getIt<ExportReportUseCase>(),
      repository: getIt<AdminRepository>(),
    ),
  );

  // Register Profile Feature (Clean Architecture)
  getIt.registerLazySingleton<ProfileAPI>(
    () => ProfileAPI(getIt<Dio>()),
  );

  getIt.registerLazySingleton<ProfileRemoteDataSource>(
    () => ProfileRemoteDataSourceImpl(getIt<ProfileAPI>()),
  );

  getIt.registerLazySingleton<ProfileRepository>(
    () => ProfileRepositoryImpl(
      remoteDataSource: getIt<ProfileRemoteDataSource>(),
      networkInfo: getIt<NetworkInfo>(),
    ),
  );

  getIt.registerLazySingleton<GetProfileUseCase>(
    () => GetProfileUseCase(getIt<ProfileRepository>()),
  );

  getIt.registerLazySingleton<UpdateProfileUseCase>(
    () => UpdateProfileUseCase(getIt<ProfileRepository>()),
  );

  getIt.registerLazySingleton<ChangePasswordUseCase>(
    () => ChangePasswordUseCase(getIt<ProfileRepository>()),
  );

  getIt.registerLazySingleton<GetNotificationPreferencesUseCase>(
    () => GetNotificationPreferencesUseCase(getIt<ProfileRepository>()),
  );

  getIt.registerLazySingleton<UpdateNotificationPreferencesUseCase>(
    () => UpdateNotificationPreferencesUseCase(getIt<ProfileRepository>()),
  );

  getIt.registerFactory<ProfileBloc>(
    () => ProfileBloc(
      getProfileUseCase: getIt<GetProfileUseCase>(),
      updateProfileUseCase: getIt<UpdateProfileUseCase>(),
      changePasswordUseCase: getIt<ChangePasswordUseCase>(),
      getNotificationPreferencesUseCase:
          getIt<GetNotificationPreferencesUseCase>(),
      updateNotificationPreferencesUseCase:
          getIt<UpdateNotificationPreferencesUseCase>(),
    ),
  );

  // Register AppConfig Feature (Clean Architecture)
  getIt.registerLazySingleton<AppConfigRemoteDataSource>(
    () => AppConfigRemoteDataSourceImpl(
      api: getIt<AppConfigAPI>(),
      networkInfo: getIt<NetworkInfo>(),
    ),
  );

  getIt.registerLazySingleton<AppConfigRepository>(
    () => AppConfigRepositoryImpl(
      remoteDataSource: getIt<AppConfigRemoteDataSource>(),
      networkInfo: getIt<NetworkInfo>(),
    ),
  );

  getIt.registerLazySingleton<GetAppConfigUseCase>(
    () => GetAppConfigUseCase(getIt<AppConfigRepository>()),
  );

  getIt.registerFactory<AppConfigBloc>(
    () => AppConfigBloc(
      getAppConfigUseCase: getIt<GetAppConfigUseCase>(),
    ),
  );

  // Register School Admin Feature (Clean Architecture)
  getIt.registerLazySingleton<SchoolAdminRemoteDataSource>(
    () => SchoolAdminRemoteDataSourceImpl(
      schoolApi: getIt<SchoolAPI>(),
      reviewApi: getIt<ReviewAPI>(),
      surveyApi: getIt<SurveyAPI>(),
    ),
  );

  getIt.registerLazySingleton<SchoolAdminRepository>(
    () => SchoolAdminRepositoryImpl(
      remoteDataSource: getIt<SchoolAdminRemoteDataSource>(),
      networkInfo: getIt<NetworkInfo>(),
    ),
  );

  getIt.registerLazySingleton<GetSchoolAdminDashboardUseCase>(
    () => GetSchoolAdminDashboardUseCase(getIt<SchoolAdminRepository>()),
  );

  getIt.registerFactory<SchoolAdminBloc>(
    () => SchoolAdminBloc(
      getDashboardUseCase: getIt<GetSchoolAdminDashboardUseCase>(),
    ),
  );
}
