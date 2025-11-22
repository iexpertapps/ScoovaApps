import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../di/injection.dart' show getIt;
import '../tokens/token_manager.dart';
import '../routing/auth_guard.dart' show AuthGuard;
import '../providers/app_providers.dart';

import '../../features/auth/presentation/screens/onboarding_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/registration_screen.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/reset_password_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/dashboard/presentation/screens/school_list_screen.dart';
import '../../features/dashboard/presentation/screens/people_list_screen.dart';
import '../../features/schools/presentation/screens/school_profile_screen.dart';
import '../../features/schools/presentation/screens/school_reviews_screen.dart';
import '../../features/schools/presentation/screens/review_submission_screen.dart';
import '../../features/schools/presentation/screens/claim_school_screen.dart';
import '../../features/schools/presentation/screens/edit_school_profile_screen.dart';
import '../../features/schools/presentation/screens/upload_school_image_screen.dart';
import '../../features/schools/presentation/screens/add_staff_screen.dart';
import '../../features/schools/presentation/screens/school_gallery_screen.dart';
import '../../features/reviews/presentation/screens/unlock_review_selection_screen.dart';
import '../../features/reviews/presentation/screens/reply_to_review_screen.dart';
import '../../features/people/presentation/screens/people_profile_screen.dart';
import '../../features/people/presentation/screens/people_reviews_screen.dart';
import '../../features/surveys/presentation/screens/survey_management_screen.dart';
import '../../features/surveys/presentation/screens/create_survey_screen.dart';
import '../../features/surveys/presentation/screens/survey_invitation_screen.dart';
import '../../features/surveys/presentation/screens/upload_csv_screen.dart';
import '../../features/subscriptions/presentation/screens/subscription_screen.dart';
import '../../features/subscriptions/presentation/screens/subscription_success_screen.dart';
import '../../features/admin/presentation/screens/admin_dashboard_screen.dart';
import '../../features/admin/presentation/screens/notifications_screen.dart';
import '../../features/admin/presentation/screens/claims_management_screen.dart';
import '../../features/admin/presentation/screens/review_moderation_detail_screen.dart';
import '../../features/admin/presentation/screens/admin_create_school_screen.dart';
import '../../features/admin/presentation/screens/admin_edit_school_screen.dart';
import '../../features/admin/presentation/screens/admin_create_person_screen.dart';
import '../../features/admin/presentation/screens/admin_edit_person_screen.dart';
import '../../features/admin/presentation/screens/reports_screen.dart';
import '../../features/schools_admin/presentation/screens/school_admin_dashboard_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/profile/presentation/screens/edit_profile_screen.dart';
import '../../features/subscriptions/presentation/screens/payment_screen.dart';
import '../../features/search/presentation/screens/search_results_screen.dart';
import '../../features/search/presentation/screens/filter_options_screen.dart';
import '../../features/search/presentation/models/search_filters.dart';
import '../../features/notifications/presentation/screens/user_notifications_screen.dart';
import '../../features/following/presentation/screens/following_list_screen.dart';
import '../../features/analytics/presentation/screens/school_analytics_screen.dart';
import '../../features/surveys/presentation/screens/survey_responses_screen.dart';
import '../../features/surveys/presentation/screens/survey_result_screen.dart';
import '../../features/schools/presentation/screens/manage_staff_screen.dart';
import '../../features/schools/presentation/screens/edit_staff_screen.dart';
import '../../features/people/domain/entities/person.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/onboarding',
    redirect: (context, state) async {
      try {
        final tokenManager = getIt<TokenManager>();
        return await AuthGuard.checkAuth(state, tokenManager);
      } catch (e) {
        // If DI not initialized, allow navigation
        return null;
      }
    },
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text('Navigation Error: ${state.error}'),
            const SizedBox(height: 16),
            Semantics(
              label: 'Go to Onboarding',
              button: true,
              child: ElevatedButton(
              onPressed: () => router.go('/onboarding'),
              child: const Text('Go to Onboarding'),
              ),
            ),
          ],
        ),
      ),
    ),
    routes: [
      // Auth Routes
      GoRoute(
        path: '/onboarding',
        name: 'onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        name: 'register',
        builder: (context, state) => const RegistrationScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        name: 'forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/reset-password',
        name: 'reset-password',
        builder: (context, state) {
          final token = state.uri.queryParameters['token'] ?? '';
          return ResetPasswordScreen(token: token);
        },
      ),

      // Dashboard Routes
      GoRoute(
        path: '/dashboard',
        name: 'dashboard',
        builder: (context, state) {
          // Fix: DashboardBloc provided here to ensure it's available for DashboardScreen
          return wrapWithDashboardBloc(DashboardScreen());
        },
      ),
      GoRoute(
        path: '/schools',
        name: 'schools',
        // Fix: SchoolBloc and DashboardBloc provided for SchoolListScreen which uses both
        builder: (context, state) => wrapWithSchoolBloc(
          wrapWithDashboardBloc(const SchoolListScreen()),
        ),
      ),
      GoRoute(
        path: '/people',
        name: 'people',
        // Fix: DashboardBloc provided for PeopleListScreen which uses it
        builder: (context, state) => wrapWithDashboardBloc(const PeopleListScreen()),
      ),
      GoRoute(
        path: '/search',
        name: 'search',
        // Fix: SchoolBloc and PeopleBloc provided for SearchResultsScreen which uses both
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          final query = extra?['query'] as String?;
          final tab = extra?['tab'] as SearchTab?;
          final filters = extra?['filters'] as SearchFilters?;
          return wrapWithSchoolBloc(
            wrapWithPeopleBloc(SearchResultsScreen(
              initialQuery: query,
              initialTab: tab,
              filters: filters,
            )),
          );
        },
      ),
      GoRoute(
        path: '/search/filters',
        name: 'search-filters',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          final query = extra?['query'] as String?;
          final tab = extra?['tab'] as SearchTab? ?? SearchTab.schools;
          final filters = extra?['filters'] as SearchFilters?;
          return FilterOptionsScreen(
            tab: tab,
            query: query,
            initialFilters: filters,
          );
        },
      ),

      // School Routes
      GoRoute(
        path: '/schools/:id',
        name: 'school-profile',
        // Fix: SchoolBloc provided for SchoolProfileScreen which uses BlocConsumer<SchoolBloc>
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return wrapWithSchoolBloc(SchoolProfileScreen(schoolId: id));
        },
      ),
      GoRoute(
        path: '/schools/:id/reviews',
        name: 'school-reviews',
        // Fix: ReviewBloc provided for SchoolReviewsScreen which uses BlocBuilder<ReviewBloc>
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return wrapWithReviewBloc(SchoolReviewsScreen(schoolId: id));
        },
      ),
      GoRoute(
        path: '/schools/:schoolId/reviews/:reviewId',
        name: 'school-review-detail',
        // Fix: Redirect to school reviews list (individual review detail not implemented, shows in list)
        redirect: (context, state) {
          final schoolId = state.pathParameters['schoolId']!;
          return '/schools/$schoolId/reviews';
        },
      ),
      GoRoute(
        path: '/schools/:id/reviews/manage',
        name: 'school-reviews-manage',
        // Fix: Redirect to school reviews list (manage is same as list view)
        redirect: (context, state) {
          final id = state.pathParameters['id']!;
          return '/schools/$id/reviews';
        },
      ),
      GoRoute(
        path: '/schools/:id/review',
        name: 'review-submission',
        // Fix: ReviewBloc, SchoolBloc, and PeopleBloc provided for ReviewSubmissionScreen
        builder: (context, state) {
          final id = state.pathParameters['id'];
          return wrapWithReviewBloc(
            wrapWithSchoolBloc(
              wrapWithPeopleBloc(ReviewSubmissionScreen(schoolId: id)),
            ),
          );
        },
      ),
      GoRoute(
        path: '/reviews/submit',
        name: 'submit-review',
        // Fix: ReviewBloc, SchoolBloc, and PeopleBloc provided for ReviewSubmissionScreen
        builder: (context, state) {
          // Optional schoolId or personId from query params
          final schoolId = state.uri.queryParameters['schoolId'];
          final personId = state.uri.queryParameters['personId'];
          return wrapWithReviewBloc(
            wrapWithSchoolBloc(
              wrapWithPeopleBloc(ReviewSubmissionScreen(
                schoolId: schoolId,
                personId: personId,
                isPersonReview: personId != null,
              )),
            ),
          );
        },
      ),
      GoRoute(
        path: '/schools/:id/claim',
        name: 'claim-school',
        // Fix: SchoolBloc provided for ClaimSchoolScreen
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return wrapWithSchoolBloc(ClaimSchoolScreen(schoolId: id));
        },
      ),
      GoRoute(
        path: '/schools/:id/edit',
        name: 'edit-school-profile',
        // Fix: SchoolBloc provided for EditSchoolProfileScreen
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return wrapWithSchoolBloc(EditSchoolProfileScreen(schoolId: id));
        },
      ),
      GoRoute(
        path: '/schools/:id/upload-image',
        name: 'upload-school-image',
        // Fix: SchoolBloc provided for UploadSchoolImageScreen
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return wrapWithSchoolBloc(UploadSchoolImageScreen(schoolId: id));
        },
      ),
      GoRoute(
        path: '/schools/:id/add-staff',
        name: 'add-staff',
        // Fix: PeopleBloc provided for AddStaffScreen
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return wrapWithPeopleBloc(AddStaffScreen(schoolId: id));
        },
      ),
      GoRoute(
        path: '/schools/:id/manage-staff',
        name: 'manage-staff',
        // Fix: PeopleBloc provided for ManageStaffScreen
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          final extra = state.extra as Map<String, dynamic>?;
          final schoolName = extra?['schoolName'] as String?;
          return wrapWithPeopleBloc(ManageStaffScreen(schoolId: id, schoolName: schoolName));
        },
      ),
      GoRoute(
        path: '/schools/:schoolId/edit-staff/:personId',
        name: 'edit-staff',
        // Fix: PeopleBloc provided for EditStaffScreen
        builder: (context, state) {
          final schoolId = state.pathParameters['schoolId']!;
          final personId = state.pathParameters['personId']!;
          final extra = state.extra as Map<String, dynamic>?;
          final person = extra?['person'] as Person?;
          return wrapWithPeopleBloc(EditStaffScreen(
            schoolId: schoolId,
            personId: personId,
            person: person,
          ));
        },
      ),
      GoRoute(
        path: '/schools/:id/gallery',
        name: 'school-gallery',
        // Fix: SchoolBloc provided for SchoolGalleryScreen
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          final extra = state.extra as Map<String, dynamic>?;
          final isOwner = extra?['isOwner'] as bool? ?? false;
          return wrapWithSchoolBloc(SchoolGalleryScreen(schoolId: id, isOwner: isOwner));
        },
      ),
      GoRoute(
        path: '/schools/:id/analytics',
        name: 'school-analytics',
        // Fix: AnalyticsBloc provided for SchoolAnalyticsScreen
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return wrapWithAnalyticsBloc(SchoolAnalyticsScreen(schoolId: id));
        },
      ),

      // People Routes
      GoRoute(
        path: '/people/:id',
        name: 'people-profile',
        // Fix: PeopleBloc provided for PeopleProfileScreen
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return wrapWithPeopleBloc(PeopleProfileScreen(personId: id));
        },
      ),
      GoRoute(
        path: '/people/:id/reviews',
        name: 'people-reviews',
        // Fix: ReviewBloc provided for PeopleReviewsScreen which uses BlocBuilder<ReviewBloc>
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return wrapWithReviewBloc(PeopleReviewsScreen(personId: id));
        },
      ),
      GoRoute(
        path: '/people/:id/review',
        name: 'people-review-submission',
        // Fix: ReviewBloc, SchoolBloc, and PeopleBloc provided for ReviewSubmissionScreen
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return wrapWithReviewBloc(
            wrapWithSchoolBloc(
              wrapWithPeopleBloc(ReviewSubmissionScreen(personId: id, isPersonReview: true)),
            ),
          );
        },
      ),

      // Survey Routes
      GoRoute(
        path: '/surveys',
        name: 'surveys',
        // Fix: SurveyBloc provided for SurveyManagementScreen
        builder: (context, state) => wrapWithSurveyBloc(const SurveyManagementScreen()),
      ),
      GoRoute(
        path: '/surveys/create',
        name: 'create-survey',
        // Fix: SurveyBloc provided for CreateSurveyScreen
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          final schoolId = extra?['schoolId'] as String?;
          return wrapWithSurveyBloc(CreateSurveyScreen(schoolId: schoolId));
        },
      ),
      GoRoute(
        path: '/surveys/:id/invite',
        name: 'survey-invitation',
        // Fix: SurveyBloc provided for SurveyInvitationScreen
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return wrapWithSurveyBloc(SurveyInvitationScreen(surveyId: id));
        },
      ),
      GoRoute(
        path: '/surveys/:id/upload-csv',
        name: 'upload-csv',
        // Fix: SurveyBloc provided for UploadCsvScreen
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return wrapWithSurveyBloc(UploadCsvScreen(surveyId: id));
        },
      ),
      GoRoute(
        path: '/surveys/:id/responses',
        name: 'survey-responses',
        // Fix: SurveyBloc provided for SurveyResponsesScreen
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          final extra = state.extra as Map<String, dynamic>?;
          final title = extra?['title'] as String?;
          return wrapWithSurveyBloc(SurveyResponsesScreen(surveyId: id, surveyTitle: title));
        },
      ),
      GoRoute(
        path: '/surveys/:id/result',
        name: 'survey-result',
        // Fix: SurveyBloc provided for SurveyResultScreen which uses BlocBuilder<SurveyBloc>
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return wrapWithSurveyBloc(SurveyResultScreen(surveyId: id));
        },
      ),
      GoRoute(
        path: '/surveys/:id',
        name: 'survey-detail',
        // Fix: Redirect to survey result screen for backward compatibility
        redirect: (context, state) {
          final id = state.pathParameters['id']!;
          return '/surveys/$id/result';
        },
      ),

      // Notifications Routes
      GoRoute(
        path: '/notifications',
        name: 'notifications',
        // Fix: NotificationsBloc provided for UserNotificationsScreen which uses it
        builder: (context, state) => wrapWithNotificationsBloc(const UserNotificationsScreen()),
      ),

      // Following Routes
      GoRoute(
        path: '/following',
        name: 'following',
        // Fix: SchoolBloc provided for FollowingListScreen which uses it
        builder: (context, state) => wrapWithSchoolBloc(const FollowingListScreen()),
      ),

      // Subscription Routes
      GoRoute(
        path: '/subscription',
        name: 'subscription',
        // Fix: SubscriptionBloc provided for SubscriptionScreen which uses BlocBuilder<SubscriptionBloc>
        builder: (context, state) => wrapWithSubscriptionBloc(const SubscriptionScreen()),
      ),
      GoRoute(
        path: '/subscription/:planId/payment',
        name: 'payment',
        // Fix: SubscriptionBloc provided for PaymentScreen which uses BlocListener<SubscriptionBloc>
        // Note: AppConfigBloc is available at root level, so no need to wrap here
        builder: (context, state) {
          final planId = state.pathParameters['planId']!;
          return wrapWithSubscriptionBloc(PaymentScreen(planId: planId));
        },
      ),
      GoRoute(
        path: '/subscription/success',
        name: 'subscription-success',
        // Fix: SubscriptionSuccessScreen is a root route (success screen), no bloc needed
        builder: (context, state) => const SubscriptionSuccessScreen(),
      ),

      // Admin Routes
      GoRoute(
        path: '/admin',
        name: 'admin',
        // Fix: AdminBloc provided for AdminDashboardScreen which uses BlocBuilder<AdminBloc>
        builder: (context, state) => wrapWithAdminBloc(const AdminDashboardScreen()),
      ),
      GoRoute(
        path: '/admin/notifications',
        name: 'admin-notifications',
        // Fix: NotificationsBloc provided for NotificationsScreen
        builder: (context, state) {
          return wrapWithNotificationsBloc(NotificationsScreen());
        },
      ),
      GoRoute(
        path: '/admin/claims',
        name: 'admin-claims',
        // Fix: AdminBloc provided for ClaimsManagementScreen
        builder: (context, state) => wrapWithAdminBloc(const ClaimsManagementScreen()),
      ),
      GoRoute(
        path: '/admin/reviews/:id/moderate',
        name: 'review-moderation-detail',
        // Fix: AdminBloc provided for ReviewModerationDetailScreen
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return wrapWithAdminBloc(ReviewModerationDetailScreen(reviewId: id));
        },
      ),
      GoRoute(
        path: '/admin/schools/create',
        name: 'admin-create-school',
        // Fix: AdminBloc provided for AdminCreateSchoolScreen
        builder: (context, state) => wrapWithAdminBloc(const AdminCreateSchoolScreen()),
      ),
      GoRoute(
        path: '/admin/schools/:id/edit',
        name: 'admin-edit-school',
        // Fix: AdminBloc provided for AdminEditSchoolScreen
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return wrapWithAdminBloc(AdminEditSchoolScreen(schoolId: id));
        },
      ),
      GoRoute(
        path: '/admin/people/create',
        name: 'admin-create-person',
        // Fix: PeopleBloc provided for AdminCreatePersonScreen
        builder: (context, state) => wrapWithPeopleBloc(const AdminCreatePersonScreen()),
      ),
      GoRoute(
        path: '/admin/people/:id/edit',
        name: 'admin-edit-person',
        // Fix: PeopleBloc provided for AdminEditPersonScreen
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          final extra = state.extra as Map<String, dynamic>?;
          final schoolId = extra?['schoolId'] as String?;
          return wrapWithPeopleBloc(AdminEditPersonScreen(personId: id, schoolId: schoolId));
        },
      ),
      GoRoute(
        path: '/admin/reports',
        name: 'admin-reports',
        // Fix: AdminBloc provided for ReportsScreen
        builder: (context, state) => wrapWithAdminBloc(const ReportsScreen()),
      ),

      // School Admin Routes
      GoRoute(
        path: '/school-admin',
        name: 'school-admin-dashboard',
        // Fix: SchoolAdminBloc provided for SchoolAdminDashboardScreen
        builder: (context, state) {
          final schoolId = state.uri.queryParameters['school_id'];
          return wrapWithSchoolAdminBloc(SchoolAdminDashboardScreen(schoolId: schoolId));
        },
      ),

      // Profile Routes
      GoRoute(
        path: '/profile',
        name: 'profile',
        // Fix: ProfileBloc provided for ProfileScreen (AuthBloc already available at root)
        builder: (context, state) => wrapWithProfileBloc(const ProfileScreen()),
      ),
      GoRoute(
        path: '/profile/edit',
        name: 'edit-profile',
        // Fix: ProfileBloc provided for EditProfileScreen which uses BlocConsumer<ProfileBloc>
        builder: (context, state) => wrapWithProfileBloc(const EditProfileScreen()),
      ),

      // Review Unlock Route
      GoRoute(
        path: '/reviews/unlock',
        name: 'unlock-review',
        // Fix: ReviewBloc provided for UnlockReviewSelectionScreen which uses BlocConsumer<ReviewBloc>
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          final schoolId = extra?['schoolId'] as String?;
          final personId = extra?['personId'] as String?;
          return wrapWithReviewBloc(UnlockReviewSelectionScreen(
            schoolId: schoolId,
            personId: personId,
          ));
        },
      ),
      // Reply to Review Route
      GoRoute(
        path: '/reviews/:id/reply',
        name: 'reply-to-review',
        // Fix: ReviewBloc provided for ReplyToReviewScreen which uses BlocConsumer<ReviewBloc>
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          final extra = state.extra as Map<String, dynamic>?;
          final review = extra?['review'];
          return wrapWithReviewBloc(ReplyToReviewScreen(reviewId: id, review: review));
        },
      ),
    ],
  );
}
