# Scoova Mobile App - Architecture Documentation

**Version:** 1.0.0  
**Last Updated:** 2025-01-XX

---

## Table of Contents

1. [Architecture Overview](#architecture-overview)
2. [Clean Architecture](#clean-architecture)
3. [State Management](#state-management)
4. [Dependency Injection](#dependency-injection)
5. [Navigation](#navigation)
6. [Network Layer](#network-layer)
7. [Storage Layer](#storage-layer)
8. [Theme System](#theme-system)
9. [Component Library](#component-library)
10. [Testing Strategy](#testing-strategy)

---

## Architecture Overview

The Scoova mobile app follows **Clean Architecture** principles with **MVVM** pattern using **BLoC** for state management.

### Architecture Layers

```
┌─────────────────────────────────────┐
│      Presentation Layer (UI)        │
│  - Screens                          │
│  - Widgets                          │
│  - BLoC                             │
└─────────────────────────────────────┘
                  ↓
┌─────────────────────────────────────┐
│        Domain Layer (Business)      │
│  - Entities                         │
│  - Use Cases                        │
│  - Repositories (Interfaces)        │
└─────────────────────────────────────┘
                  ↓
┌─────────────────────────────────────┐
│         Data Layer (Infrastructure) │
│  - Repositories (Implementations)   │
│  - Data Sources                     │
│  - Models (DTOs)                    │
└─────────────────────────────────────┘
```

---

## Clean Architecture

### Layer Responsibilities

#### Presentation Layer
- **Location:** `lib/features/{feature}/presentation/`
- **Responsibilities:**
  - UI rendering
  - User input handling
  - State management (BLoC)
  - Navigation

#### Domain Layer
- **Location:** `lib/features/{feature}/domain/`
- **Responsibilities:**
  - Business logic
  - Use cases
  - Entity definitions
  - Repository interfaces

#### Data Layer
- **Location:** `lib/features/{feature}/data/`
- **Responsibilities:**
  - API communication
  - Local storage
  - Data transformation (DTOs → Entities)
  - Repository implementations

---

## State Management

### BLoC Pattern

The app uses **BLoC (Business Logic Component)** pattern for state management.

#### BLoC Structure

```dart
// Event
abstract class FeatureEvent extends Equatable {
  const FeatureEvent();
}

class LoadFeatureEvent extends FeatureEvent {
  final String id;
  const LoadFeatureEvent(this.id);
  
  @override
  List<Object?> get props => [id];
}

// State
abstract class FeatureState extends Equatable {
  const FeatureState();
}

class FeatureLoading extends FeatureState {}
class FeatureLoaded extends FeatureState {
  final Feature data;
  const FeatureLoaded(this.data);
  
  @override
  List<Object?> get props => [data];
}

// BLoC
class FeatureBloc extends Bloc<FeatureEvent, FeatureState> {
  final GetFeatureUseCase getFeatureUseCase;
  
  FeatureBloc({required this.getFeatureUseCase}) 
    : super(FeatureInitial()) {
    on<LoadFeatureEvent>(_onLoadFeature);
  }
  
  Future<void> _onLoadFeature(
    LoadFeatureEvent event,
    Emitter<FeatureState> emit,
  ) async {
    emit(FeatureLoading());
    final result = await getFeatureUseCase.execute(event.id);
    result.foldNamed(
      onSuccess: (data) => emit(FeatureLoaded(data)),
      onFailure: (failure) => emit(FeatureError(failure.message)),
    );
  }
}
```

---

## Dependency Injection

### GetIt + Injectable

The app uses **GetIt** for dependency injection with **Injectable** for code generation.

#### Registration

```dart
// injection.dart
@InjectableInit()
Future<void> configureDependencies() async {
  getIt.init();
}

// Use case registration
@injectable
class GetFeatureUseCase {
  final FeatureRepository repository;
  
  GetFeatureUseCase(this.repository);
  
  Future<Result<Feature>> execute(String id) async {
    return await repository.getFeature(id);
  }
}
```

#### Usage

```dart
// In BLoC
class FeatureBloc extends Bloc<FeatureEvent, FeatureState> {
  final GetFeatureUseCase getFeatureUseCase;
  
  FeatureBloc({required this.getFeatureUseCase});
}

// In screen
BlocProvider(
  create: (context) => GetIt.instance<FeatureBloc>(),
  child: FeatureScreen(),
)
```

---

## Navigation

### GoRouter

The app uses **GoRouter** for declarative navigation.

#### Route Definition

```dart
final router = GoRouter(
  routes: [
    GoRoute(
      path: '/features/:id',
      name: 'feature-detail',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return FeatureDetailScreen(featureId: id);
      },
    ),
  ],
);
```

#### Navigation

```dart
// Navigate
context.go('/features/123');

// Push
context.push('/features/123');

// Pop
context.pop();
```

---

## Network Layer

### Retrofit + Dio

The app uses **Retrofit** for API service generation and **Dio** for HTTP requests.

#### API Service Definition

```dart
@RestApi()
abstract class FeatureAPI {
  factory FeatureAPI(Dio dio, {String baseUrl}) = _FeatureAPI;
  
  @GET('/features/{id}/')
  Future<FeatureDTO> getFeature(@Path('id') String id);
  
  @POST('/features/')
  Future<FeatureDTO> createFeature(@Body() Map<String, dynamic> body);
}
```

#### Error Handling

```dart
class ApiInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 401) {
      // Handle unauthorized
    }
    handler.next(err);
  }
}
```

---

## Storage Layer

### Secure Storage + SharedPreferences

- **Flutter Secure Storage:** For sensitive data (tokens, credentials)
- **SharedPreferences:** For app preferences and settings
- **SQLite (sqflite):** For local caching (if needed)

#### Usage

```dart
// Secure storage
final storage = FlutterSecureStorage();
await storage.write(key: 'token', value: token);

// Shared preferences
final prefs = await SharedPreferences.getInstance();
await prefs.setString('theme', 'dark');
```

---

## Theme System

### Token-Based Design System

The app uses a token-based theme system for consistent styling.

#### Color Tokens

```dart
class AppColors {
  // Primary
  static const primary500 = Color(0xFF0066CC);
  static const primary600 = Color(0xFF0052A3);
  
  // Neutral
  static const neutral0 = Color(0xFFFFFFFF);
  static const neutral500 = Color(0xFF6B7280);
}
```

#### Typography

```dart
class AppTypography {
  static TextStyle h1({Color? color}) {
    return TextStyle(
      fontSize: 32,
      fontWeight: FontWeight.bold,
      color: color ?? AppColors.neutral800,
    );
  }
}
```

#### Spacing

```dart
class AppSpacing {
  static const spacing2 = 8.0;
  static const spacing4 = 16.0;
  static const spacing6 = 24.0;
}
```

---

## Component Library

### Reusable Components

All reusable UI components are located in `lib/components/`.

#### Component Structure

```
components/
├── buttons/
│   ├── app_button.dart
│   └── icon_button.dart
├── cards/
│   ├── app_card.dart
│   └── school_card.dart
├── inputs/
│   └── app_text_field.dart
└── ...
```

#### Component Usage

```dart
AppButton(
  label: 'Submit',
  variant: ButtonVariant.primary,
  onPressed: () {},
)

AppCard(
  variant: CardVariant.elevated,
  child: Text('Content'),
)
```

---

## Testing Strategy

### Test Structure

```
test/
├── features/
│   └── {feature}/
│       ├── presentation/
│       │   ├── bloc/
│       │   └── screens/
│       └── domain/
│           └── usecases/
└── helpers/
    └── test_setup.dart
```

### Test Types

1. **Unit Tests** - Use cases, repositories
2. **Widget Tests** - UI components
3. **BLoC Tests** - State management
4. **Integration Tests** - End-to-end flows

---

## Best Practices

### Code Organization

1. **Feature-based structure** - Group by feature, not by type
2. **Single Responsibility** - Each class has one purpose
3. **Dependency Inversion** - Depend on abstractions
4. **Separation of Concerns** - Clear layer boundaries

### Naming Conventions

- **Screens:** `{Feature}Screen`
- **BLoCs:** `{Feature}Bloc`
- **Use Cases:** `{Action}{Feature}UseCase`
- **Repositories:** `{Feature}Repository`
- **Entities:** `{Feature}` (no suffix)

### Error Handling

- Use `Result<T>` type for operations that can fail
- Handle errors at the appropriate layer
- Provide user-friendly error messages
- Log errors for debugging

---

## Additional Resources

- [Clean Architecture Guide](https://blog.cleancoder.com/uncle-bob/2012/08/13/the-clean-architecture.html)
- [BLoC Pattern Documentation](https://bloclibrary.dev/)
- [Flutter Best Practices](https://docs.flutter.dev/development/best-practices)

---

**End of Architecture Documentation**

