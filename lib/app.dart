import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'presentation/providers/template_provider.dart';
import 'presentation/providers/theme_provider.dart';
import 'presentation/providers/auth_provider.dart';
import 'presentation/providers/notification_provider.dart';
import 'presentation/providers/checklist_provider.dart';
import 'presentation/providers/shared_provider.dart';
import 'data/datasources/shared_remote_datasource.dart';
import 'data/repositories/shared_repository.dart';
import 'presentation/screens/login_screen.dart';
import 'presentation/screens/register_screen.dart';
import 'presentation/screens/main_shell.dart';
import 'presentation/screens/checklist_detail_screen.dart';
import 'presentation/screens/create_screen.dart';
import 'presentation/screens/notifications_screen.dart';
import 'data/repositories/template_repository_impl.dart';
import 'data/datasources/template_local_datasource.dart';
import 'data/datasources/template_remote_datasource.dart';
import 'core/network/api_client.dart';
import 'domain/usecases/get_featured_templates_usecase.dart';
import 'domain/usecases/get_template_by_id_usecase.dart';
import 'domain/usecases/get_templates_paginated_usecase.dart';
import 'domain/usecases/search_templates_usecase.dart';
import 'domain/usecases/filter_templates_by_category_usecase.dart';
import 'domain/entities/checklist_entity.dart';

/// Widget that checks auth state and routes to login or main screen
/// Uses Selector to only rebuild when isAuthenticated or isLoading changes
/// (not on every notifyListeners call - prevents login screen rebuild on error)
class _AuthWrapper extends StatelessWidget {
  const _AuthWrapper();

  @override
  Widget build(BuildContext context) {
    return Selector<AuthProvider, ({bool isLoading, bool isAuthenticated})>(
      selector: (_, auth) => (
        isLoading: auth.state == AuthState.initial || auth.state == AuthState.loading,
        isAuthenticated: auth.isAuthenticated,
      ),
      builder: (context, state, child) {
        // Show loading while checking auth state
        if (state.isLoading) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        // If authenticated, go to main screen
        if (state.isAuthenticated) {
          return const MainShell();
        }

        // Otherwise, show login screen
        return const LoginScreen();
      },
    );
  }
}

/// Main CheckFlow application widget
class CheckFlowApp extends StatelessWidget {
  const CheckFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Theme Provider
        ChangeNotifierProvider(
          create: (_) => ThemeProvider(),
        ),

        // Auth Provider - initialize on creation
        ChangeNotifierProvider(
          create: (_) {
            final authProvider = AuthProvider();
            authProvider.init(); // Check saved auth state
            return authProvider;
          },
        ),

        // Notification Provider
        ChangeNotifierProvider(
          create: (_) => NotificationProvider(),
        ),

        // Checklist Provider
        ChangeNotifierProvider(
          create: (_) => ChecklistProvider(),
        ),

        // Template Provider with dependencies
        ChangeNotifierProvider(
          create: (_) {
            // Create data sources
            final localDataSource = TemplateLocalDataSource();
            final apiClient = ApiClient();
            final remoteDataSource = TemplateRemoteDataSource(apiClient);

            // Create repository
            final repository = TemplateRepositoryImpl(
              localDataSource: localDataSource,
              remoteDataSource: remoteDataSource,
              useRemote: true,
            );

            // Create use cases
            final getFeaturedTemplatesUseCase = GetFeaturedTemplatesUseCase(repository);
            final getTemplateByIdUseCase = GetTemplateByIdUseCase(repository);
            final getTemplatesPaginatedUseCase = GetTemplatesPaginatedUseCase(repository);
            final searchTemplatesUseCase = SearchTemplatesUseCase(repository);
            final filterTemplatesByCategoryUseCase = FilterTemplatesByCategoryUseCase(repository);

            // Create and return provider
            return TemplateProvider(
              getFeaturedTemplatesUseCase: getFeaturedTemplatesUseCase,
              getTemplateByIdUseCase: getTemplateByIdUseCase,
              getTemplatesPaginatedUseCase: getTemplatesPaginatedUseCase,
              searchTemplatesUseCase: searchTemplatesUseCase,
              filterTemplatesByCategoryUseCase: filterTemplatesByCategoryUseCase,
            );
          },
        ),

        // Shared Provider
        ChangeNotifierProvider(
          create: (_) {
            final remoteDataSource = SharedRemoteDataSource();
            final repository = SharedRepository(remoteDataSource: remoteDataSource);
            return SharedProvider(repository: repository);
          },
        ),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: 'Do Verify',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.themeMode,
            home: const _AuthWrapper(), // Use auth wrapper instead of fixed route
            onGenerateRoute: _generateRoute,
          );
        },
      ),
    );
  }

  Route<dynamic>? _generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/':
      case '/login':
        return MaterialPageRoute(
          builder: (_) => const LoginScreen(),
          settings: settings,
        );

      case '/register':
        return MaterialPageRoute(
          builder: (_) => const RegisterScreen(),
          settings: settings,
        );

      case '/main':
        return MaterialPageRoute(
          builder: (_) => const MainShell(),
          settings: settings,
        );

      case '/home':
        // Navigate to MainShell with Home tab (index 0)
        return MaterialPageRoute(
          builder: (_) => const MainShell(initialIndex: 0),
          settings: settings,
        );

      case '/templates':
        // Navigate to MainShell with Templates tab (index 1)
        return MaterialPageRoute(
          builder: (_) => const MainShell(initialIndex: 1),
          settings: settings,
        );

      case '/checklist':
        final checklist = settings.arguments as ChecklistEntity?;
        return MaterialPageRoute(
          builder: (_) => ChecklistDetailScreen(checklist: checklist),
          settings: settings,
        );

      case '/create':
        final templateData = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => CreateScreen(templateData: templateData),
          settings: settings,
        );

      case '/shared':
        // Navigate to MainShell with Shared tab (index 2)
        return MaterialPageRoute(
          builder: (_) => const MainShell(initialIndex: 2),
          settings: settings,
        );

      case '/profile':
        // Navigate to MainShell with Profile tab (index 3)
        return MaterialPageRoute(
          builder: (_) => const MainShell(initialIndex: 3),
          settings: settings,
        );

      case '/notifications':
        return MaterialPageRoute(
          builder: (_) => const NotificationsScreen(),
          settings: settings,
        );

      default:
        return MaterialPageRoute(
          builder: (_) => const MainShell(),
          settings: settings,
        );
    }
  }
}
