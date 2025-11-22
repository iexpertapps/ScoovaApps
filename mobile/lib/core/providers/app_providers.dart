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

/// Provider wrapper utilities for wrapping screens with required blocs.
/// 
/// These functions ensure that screens have access to the blocs they need
/// without requiring manual BlocProvider setup in each route.
/// 
/// Usage:
/// ```dart
/// builder: (context, state) {
///   return wrapWithSchoolBloc(
///     SchoolProfileScreen(schoolId: id),
///   );
/// }
/// ```

/// Wraps a widget with SchoolBloc provider.
/// 
/// Fix: Ensures SchoolBloc is available for screens that need it,
/// preventing "Could not find the correct Provider" errors.
Widget wrapWithSchoolBloc(Widget child) {
  return BlocProvider(
    create: (context) => getIt<SchoolBloc>(),
    child: child,
  );
}

/// Wraps a widget with PeopleBloc provider.
/// 
/// Fix: Ensures PeopleBloc is available for screens that need it,
/// preventing "Could not find the correct Provider" errors.
Widget wrapWithPeopleBloc(Widget child) {
  return BlocProvider(
    create: (context) => getIt<PeopleBloc>(),
    child: child,
  );
}

/// Wraps a widget with ReviewBloc provider.
/// 
/// Fix: Ensures ReviewBloc is available for screens that need it,
/// preventing "Could not find the correct Provider" errors.
Widget wrapWithReviewBloc(Widget child) {
  return BlocProvider(
    create: (context) => getIt<ReviewBloc>(),
    child: child,
  );
}

/// Wraps a widget with SurveyBloc provider.
/// 
/// Fix: Ensures SurveyBloc is available for screens that need it,
/// preventing "Could not find the correct Provider" errors.
Widget wrapWithSurveyBloc(Widget child) {
  return BlocProvider(
    create: (context) => getIt<SurveyBloc>(),
    child: child,
  );
}

/// Wraps a widget with SubscriptionBloc provider.
/// 
/// Fix: Ensures SubscriptionBloc is available for screens that need it,
/// preventing "Could not find the correct Provider" errors.
Widget wrapWithSubscriptionBloc(Widget child) {
  return BlocProvider(
    create: (context) => getIt<SubscriptionBloc>(),
    child: child,
  );
}

/// Wraps a widget with PaymentBloc provider.
/// 
/// Fix: Ensures PaymentBloc is available for screens that need it,
/// preventing "Could not find the correct Provider" errors.
Widget wrapWithPaymentBloc(Widget child) {
  return BlocProvider(
    create: (context) => getIt<PaymentBloc>(),
    child: child,
  );
}

/// Wraps a widget with AdminBloc provider.
/// 
/// Fix: Ensures AdminBloc is available for screens that need it,
/// preventing "Could not find the correct Provider" errors.
Widget wrapWithAdminBloc(Widget child) {
  return BlocProvider(
    create: (context) => getIt<AdminBloc>(),
    child: child,
  );
}

/// Wraps a widget with ProfileBloc provider.
/// 
/// Fix: Ensures ProfileBloc is available for screens that need it,
/// preventing "Could not find the correct Provider" errors.
Widget wrapWithProfileBloc(Widget child) {
  return BlocProvider(
    create: (context) => getIt<ProfileBloc>(),
    child: child,
  );
}

/// Wraps a widget with DashboardBloc provider.
/// 
/// Fix: Ensures DashboardBloc is available for screens that need it,
/// preventing "Could not find the correct Provider" errors.
Widget wrapWithDashboardBloc(Widget child) {
  return BlocProvider(
    create: (context) => getIt<DashboardBloc>(),
    child: child,
  );
}

/// Wraps a widget with AnalyticsBloc provider.
/// 
/// Fix: Ensures AnalyticsBloc is available for screens that need it,
/// preventing "Could not find the correct Provider" errors.
Widget wrapWithAnalyticsBloc(Widget child) {
  return BlocProvider(
    create: (context) => getIt<AnalyticsBloc>(),
    child: child,
  );
}

/// Wraps a widget with NotificationsBloc provider.
/// 
/// Fix: Ensures NotificationsBloc is available for screens that need it,
/// preventing "Could not find the correct Provider" errors.
Widget wrapWithNotificationsBloc(Widget child) {
  return BlocProvider(
    create: (context) => getIt<NotificationsBloc>(),
    child: child,
  );
}

/// Wraps a widget with SchoolAdminBloc provider.
/// 
/// Fix: Ensures SchoolAdminBloc is available for screens that need it,
/// preventing "Could not find the correct Provider" errors.
Widget wrapWithSchoolAdminBloc(Widget child) {
  return BlocProvider(
    create: (context) => getIt<SchoolAdminBloc>(),
    child: child,
  );
}

