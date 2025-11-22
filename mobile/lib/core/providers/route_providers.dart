import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../di/injection.dart' show getIt;

// Import all blocs
import '../../features/schools/presentation/bloc/school_bloc.dart';
import '../../features/people/presentation/bloc/people_bloc.dart';
import '../../features/reviews/presentation/bloc/review_bloc.dart';
import '../../features/surveys/presentation/bloc/survey_bloc.dart';
import '../../features/subscriptions/presentation/bloc/subscription_bloc.dart';
import '../../features/admin/presentation/bloc/admin_bloc.dart';
import '../../features/profile/presentation/bloc/profile_bloc.dart';
import '../../features/dashboard/presentation/bloc/dashboard_bloc.dart';
import '../../features/analytics/presentation/bloc/analytics_bloc.dart';
import '../../features/notifications/presentation/bloc/notifications_bloc.dart';
import '../../features/schools_admin/presentation/bloc/school_admin_bloc.dart';
import '../../features/subscriptions/presentation/bloc/payment_bloc.dart';

/// Enum to identify bloc types for route-level provider wrapping.
/// 
/// This allows type-safe provider wrapping without importing bloc types
/// directly in route definitions.
enum BlocType {
  school,
  people,
  review,
  survey,
  subscription,
  payment,
  admin,
  profile,
  dashboard,
  analytics,
  notifications,
  schoolAdmin,
}

/// Wraps a widget with multiple bloc providers based on a list of bloc types.
/// 
/// This is a centralized system for providing blocs at route level.
/// It automatically provides blocs from GetIt based on the requested types.
/// 
/// Fix: Ensures all required blocs are available for screens,
/// preventing "Could not find the correct Provider" errors.
/// 
/// Usage:
/// ```dart
/// builder: (context, state) {
///   return wrapWithProviders(
///     ReviewSubmissionScreen(schoolId: id),
///     [BlocType.review, BlocType.school, BlocType.people],
///   );
/// }
/// ```
Widget wrapWithProviders(Widget child, List<BlocType> blocTypes) {
  if (blocTypes.isEmpty) {
    return child;
  }

  // Build list of providers
  final providers = <BlocProvider>[];

  for (final blocType in blocTypes) {
    switch (blocType) {
      case BlocType.school:
        providers.add(
          BlocProvider<SchoolBloc>(
            create: (context) => getIt<SchoolBloc>(),
          ),
        );
        break;
      case BlocType.people:
        providers.add(
          BlocProvider<PeopleBloc>(
            create: (context) => getIt<PeopleBloc>(),
          ),
        );
        break;
      case BlocType.review:
        providers.add(
          BlocProvider<ReviewBloc>(
            create: (context) => getIt<ReviewBloc>(),
          ),
        );
        break;
      case BlocType.survey:
        providers.add(
          BlocProvider<SurveyBloc>(
            create: (context) => getIt<SurveyBloc>(),
          ),
        );
        break;
      case BlocType.subscription:
        providers.add(
          BlocProvider<SubscriptionBloc>(
            create: (context) => getIt<SubscriptionBloc>(),
          ),
        );
        break;
      case BlocType.payment:
        providers.add(
          BlocProvider<PaymentBloc>(
            create: (context) => getIt<PaymentBloc>(),
          ),
        );
        break;
      case BlocType.admin:
        providers.add(
          BlocProvider<AdminBloc>(
            create: (context) => getIt<AdminBloc>(),
          ),
        );
        break;
      case BlocType.profile:
        providers.add(
          BlocProvider<ProfileBloc>(
            create: (context) => getIt<ProfileBloc>(),
          ),
        );
        break;
      case BlocType.dashboard:
        providers.add(
          BlocProvider<DashboardBloc>(
            create: (context) => getIt<DashboardBloc>(),
          ),
        );
        break;
      case BlocType.analytics:
        providers.add(
          BlocProvider<AnalyticsBloc>(
            create: (context) => getIt<AnalyticsBloc>(),
          ),
        );
        break;
      case BlocType.notifications:
        providers.add(
          BlocProvider<NotificationsBloc>(
            create: (context) => getIt<NotificationsBloc>(),
          ),
        );
        break;
      case BlocType.schoolAdmin:
        providers.add(
          BlocProvider<SchoolAdminBloc>(
            create: (context) => getIt<SchoolAdminBloc>(),
          ),
        );
        break;
    }
  }

  // Always use MultiBlocProvider for consistency, even with single provider
  return MultiBlocProvider(
    providers: providers,
    child: child,
  );
}

