import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import 'core/di/injection.dart';
import 'core/router/app_router.dart';
import 'core/theme/dynamic_theme.dart';
import 'core/deep_linking/deep_link_handler.dart';
import 'core/utils/device_info_helper.dart';
import 'core/services/stripe_service.dart';
import 'core/config/config_service.dart';
import 'theme/typography.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/app_config/presentation/bloc/app_config_bloc.dart';
import 'features/app_config/domain/entities/app_config.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // Initialize dependency injection (idempotent - won't re-register if already done)
    await configureDependencies();

    // Initialize deep linking (non-blocking - errors won't prevent app from starting)
    try {
      final deepLinkHandler = DeepLinkHandler(AppRouter.router);
      await deepLinkHandler.initialize();
    } catch (e) {
      // Log error but don't prevent app from starting
      debugPrint('Deep linking initialization failed: $e');
    }

    runApp(const ScoovaApp());
  } catch (e, stackTrace) {
    // If initialization fails completely, show error screen
    debugPrint('App initialization failed: $e');
    debugPrint('Stack trace: $stackTrace');
    runApp(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                Text('App initialization failed'),
                const SizedBox(height: 8),
                Text('$e', style: AppTypography.caption()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ScoovaApp extends StatelessWidget {
  const ScoovaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) =>
              GetIt.instance<AuthBloc>()..add(CheckAuthStatusEvent()),
        ),
        BlocProvider(
          create: (context) {
            final bloc = GetIt.instance<AppConfigBloc>();
            // Load app config on startup with platform detection
            final platform = DeviceInfoHelper.getPlatform();
            bloc.add(LoadAppConfigEvent(platform: platform));
            return bloc;
          },
        ),
      ],
      child: BlocBuilder<AppConfigBloc, AppConfigState>(
        builder: (context, appConfigState) {
          // Get AppConfig from state
          AppConfig? appConfig;
          if (appConfigState is AppConfigLoaded) {
            appConfig = appConfigState.config;
          } else if (appConfigState is AppConfigNotModified) {
            appConfig = appConfigState.cachedConfig;
          }
          // For AppConfigInitial, AppConfigLoading, and AppConfigError states,
          // appConfig will be null and we'll use default theme

          // Update ConfigService with current AppConfig (ReAct resolver will handle fallback)
          // This ensures ConfigService always has the latest config, even if null
          ConfigService.updateConfig(appConfig);

          // Initialize Stripe with AppConfig if available
          // StripeService will handle fallback to environment variables
          StripeService.initialize(appConfig);

          // Use dynamic theme - ReAct resolver ensures we always get valid colors
          // Even if appConfig is null, DynamicTheme will use MD design system fallback
          final lightTheme = DynamicTheme.createLightTheme(appConfig);
          final darkTheme = DynamicTheme.createDarkTheme(appConfig);

          // Always return MaterialApp, even during loading/error states
          // This ensures the app always has a valid widget tree
          return MaterialApp.router(
            title: 'Scoova',
            theme: lightTheme,
            darkTheme: darkTheme,
            themeMode: ThemeMode.system,
            routerConfig: AppRouter.router,
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    );
  }
}
