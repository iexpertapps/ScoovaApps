import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../../components/navigation/app_app_bar.dart';
import '../../../../../components/buttons/app_button.dart';
import '../../../../../theme/colors.dart';
import '../../../../../theme/spacing.dart';
import '../../../../../theme/typography.dart';
import '../../../../../theme/radius.dart';
import '../../../../../theme/motion.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppAppBar(
        title: 'Welcome',
        // Fix: Removed forceHideBackButton - auto-detection handles root routes
        // Onboarding is a root route, so back button will be hidden automatically
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                children: [
                  _buildOnboardingPage(
                    title: 'Welcome to Scoova',
                    description:
                        'Discover and review international schools worldwide',
                    icon: Icons.school,
                  ),
                  _buildOnboardingPage(
                    title: 'Share Your Experience',
                    description: 'Help others by sharing your honest reviews',
                    icon: Icons.rate_review,
                  ),
                  _buildOnboardingPage(
                    title: 'Find Your Perfect School',
                    description: 'Search by location, curriculum, and more',
                    icon: Icons.search,
                  ),
                ],
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(3, (index) {
                return Container(
                  margin: AppSpacing.symmetricDirectional(
                      horizontal: AppSpacing.space_4),
                  width: _currentPage == index ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: _currentPage == index
                        ? AppColors.primary500
                        : AppColors.neutral200,
                    borderRadius: BorderRadius.circular(AppRadius.radius_4),
                  ),
                );
              }),
            ),
            const SizedBox(height: AppSpacing.spacing8),
            Padding(
              padding: AppSpacing.allDirectional(AppSpacing.space_16),
              child: Row(
                children: [
                  if (_currentPage > 0)
                    Expanded(
                      child: AppButton(
                        label: 'Previous',
                        variant: ButtonVariant.secondary,
                        onPressed: () {
                          _pageController.previousPage(
                            duration: AppMotion.motionDefault, // 250ms
                            curve: AppMotion.motionDefaultCurve,
                          );
                        },
                      ),
                    ),
                  if (_currentPage > 0)
                    const SizedBox(width: AppSpacing.spacing4),
                  Expanded(
                    child: AppButton(
                      label: _currentPage < 2 ? 'Next' : 'Get Started',
                      variant: ButtonVariant.primary,
                      onPressed: () {
                        if (_currentPage < 2) {
                          _pageController.nextPage(
                            duration: AppMotion.motionDefault, // 250ms
                            curve: AppMotion.motionDefaultCurve,
                          );
                        } else {
                          context.go('/login');
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOnboardingPage({
    required String title,
    required String description,
    required IconData icon,
  }) {
    return Padding(
      padding: AppSpacing.allDirectional(AppSpacing.space_32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 100, color: AppColors.primary500),
          const SizedBox(height: AppSpacing.spacing8),
          Text(
            title,
            style: AppTypography.displayXL(),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.spacing4),
          Text(
            description,
            style: AppTypography.bodyM(),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
