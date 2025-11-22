# Scoova Mobile Architecture

**Version:** 2.0  
**Date:** 2025-01-02

---

## Executive Summary

Scoova mobile apps follow Clean Architecture with MVVM pattern, organized into feature-based modules for scalability and team autonomy. The architecture separates business logic from UI frameworks through four layers (Presentation, Domain, Data, Infrastructure), enabling >80% test coverage, offline-first capabilities, and platform independence. We use Riverpod (Flutter) or native DI frameworks for dependency injection, repository pattern for data access, and implement comprehensive caching, error handling, and observability. The modular structure supports parallel development, independent feature releases, and gradual migration from monolithic codebases while maintaining GDPR compliance and UK data residency.

---

## Architecture Overview

### Layer Diagram

```mermaid
graph TD
    A[Presentation Layer<br/>Widgets/Views, ViewModels] --> B[Domain Layer<br/>Entities, UseCases, Repository Interfaces]
    B --> C[Data Layer<br/>Repository Impl, Data Sources, DTOs]
    C --> D[Infrastructure Layer<br/>Network, Storage, Auth, Platform]
```

**ASCII Alternative:**
```
┌─────────────────────────────────────┐
│  Presentation (UI, ViewModels)      │
└──────────────┬──────────────────────┘
               │
┌──────────────▼──────────────────────┐
│  Domain (Entities, UseCases)         │
└──────────────┬──────────────────────┘
               │
┌──────────────▼──────────────────────┐
│  Data (Repositories, DTOs)          │
└──────────────┬──────────────────────┘
               │
┌──────────────▼──────────────────────┐
│  Infrastructure (Network, Storage)   │
└──────────────────────────────────────┘
```

### Layer Rationale

- **Presentation**: UI rendering and user interaction, platform-specific
- **Domain**: Pure business logic, framework-agnostic, testable
- **Data**: Data access abstraction, handles remote/local/cache coordination
- **Infrastructure**: Platform services, shared utilities, cross-cutting concerns

**Dependency Rule**: Dependencies flow inward. Outer layers depend on inner layers, never reverse.

---

## Core Principles

- **SOLID**: Single Responsibility (one class, one reason to change), Open/Closed (extensible without modification), Liskov Substitution (interfaces substitutable), Interface Segregation (focused interfaces), Dependency Inversion (depend on abstractions)
- **Single Responsibility**: ViewModels manage UI state only, UseCases execute single operations, Repositories abstract data access
- **Separation of Concerns**: Clear boundaries between UI, business logic, and data access
- **Testability**: All business logic unit testable without UI, dependencies injected via interfaces
- **Dependency Inversion**: High-level modules depend on abstractions (interfaces), not concretions
- **Interface-based Boundaries**: Module communication via public interfaces, internal implementation hidden
- **Explicit Side-effects**: Navigation, dialogs, analytics isolated and testable

---

## Patterns & Mapping

### MVVM to Clean Architecture

| MVVM Component | Clean Architecture Layer | Responsibilities |
|---------------|-------------------------|------------------|
| View/Widget | Presentation | UI rendering, user gestures, observes ViewModel |
| ViewModel | Presentation | UI state management, coordinates UseCases, handles side effects |
| UseCase/Interactor | Domain | Single business operation, pure logic, returns Result/Either |
| Repository Interface | Domain | Data access contract, defined in domain |
| Repository Implementation | Data | Coordinates remote/local/cache, implements domain interface |
| Data Source | Data | Single data source (API, database, cache) |

### Modular (Moulder) Approach

**Module Types:**
- **Feature Modules** (`feature_*`): Self-contained features (auth, schools, reviews)
- **Core Modules** (`core_*`): Shared infrastructure (network, storage, ui)
- **Infrastructure Modules** (`infra_*`): Platform-specific (push, analytics)

**Module Boundaries:**
- Feature modules can depend on core modules, not other features
- Core modules have stable APIs, breaking changes in major versions
- Public interfaces exported, internal implementation private

**Example Public Interface:**
```dart
// feature_schools/domain/repositories/school_repository.dart
abstract class SchoolRepository {
  Future<Either<Failure, School>> getSchoolDetail(String id);
}

// feature_schools/schools_feature.dart (public API)
export 'domain/repositories/school_repository.dart';
export 'domain/entities/school.dart';
```

---

## Folder / Package Structure

### Flutter Structure

```
lib/
├── main.dart
├── core/
│   ├── common/          # Constants, extensions, utils, errors
│   ├── network/          # API client, interceptors
│   ├── storage/          # Database, preferences, cache
│   ├── auth/             # Authentication service
│   └── ui/               # Theme, widgets, routing
└── features/
    ├── schools/
    │   ├── domain/
    │   │   ├── entities/school.dart
    │   │   ├── repositories/school_repository.dart
    │   │   └── usecases/get_school_detail_usecase.dart
    │   ├── data/
    │   │   ├── repositories/school_repository_impl.dart
    │   │   ├── datasources/school_remote_datasource.dart
    │   │   └── models/school_dto.dart
    │   └── presentation/
    │       ├── screens/school_detail_screen.dart
    │       ├── viewmodels/school_detail_viewmodel.dart
    │       └── widgets/school_card.dart
    └── reviews/          # Same structure
```

**Naming Conventions:**
- Files: `snake_case.dart`
- Classes: `PascalCase`
- Variables: `camelCase`
- Constants: `SCREAMING_SNAKE_CASE`

### iOS (Swift) Structure

```
Sources/
├── App/
│   └── AppDelegate.swift
├── Core/
│   ├── Common/          # Extensions, Utils, Errors
│   ├── Network/         # APIClient, Interceptors
│   ├── Storage/         # Database, Keychain
│   └── UI/              # Theme, Components
└── Features/
    ├── Schools/
    │   ├── Domain/
    │   │   ├── Entities/School.swift
    │   │   ├── Repositories/SchoolRepository.swift (protocol)
    │   │   └── UseCases/GetSchoolDetailUseCase.swift
    │   ├── Data/
    │   │   ├── Repositories/SchoolRepositoryImpl.swift
    │   │   ├── DataSources/SchoolRemoteDataSource.swift
    │   │   └── Models/SchoolDTO.swift
    │   └── Presentation/
    │       ├── Views/SchoolDetailView.swift
    │       └── ViewModels/SchoolDetailViewModel.swift
    └── Reviews/         # Same structure
```

### Android (Kotlin) Structure

```
app/src/main/java/com/scoova/
├── core/
│   ├── common/          # Extensions, Utils, Errors
│   ├── network/         # ApiClient, Interceptors
│   ├── storage/         # Database, Preferences
│   └── ui/               # Theme, Components
└── features/
    ├── schools/
    │   ├── domain/
    │   │   ├── entities/School.kt
    │   │   ├── repositories/SchoolRepository.kt (interface)
    │   │   └── usecases/GetSchoolDetailUseCase.kt
    │   ├── data/
    │   │   ├── repositories/SchoolRepositoryImpl.kt
    │   │   ├── datasources/SchoolRemoteDataSource.kt
    │   │   └── models/SchoolDTO.kt
    │   └── presentation/
    │       ├── ui/SchoolDetailFragment.kt
    │       └── viewmodel/SchoolDetailViewModel.kt
    └── reviews/         # Same structure
```

**Gradle Modules:**
```gradle
// settings.gradle
include ':app'
include ':core:common'
include ':core:network'
include ':features:schools'
include ':features:reviews'
```

---

## Interfaces & Contracts

### Repository Interface (Domain)

```dart
// Domain layer - no dependencies
abstract class SchoolRepository {
  Future<Either<Failure, School>> getSchoolDetail(String id);
  Future<Either<Failure, List<School>>> getSchools({
    int page = 1,
    int pageSize = 20,
  });
}
```

### Repository Implementation (Data)

```dart
// Data layer - implements domain interface
class SchoolRepositoryImpl implements SchoolRepository {
  final SchoolRemoteDataSource remoteDataSource;
  final SchoolLocalDataSource localDataSource;
  final NetworkInfo networkInfo;
  
  @override
  Future<Either<Failure, School>> getSchoolDetail(String id) async {
    if (await networkInfo.isConnected) {
      try {
        final dto = await remoteDataSource.getSchoolDetail(id);
        return Right(dto.toEntity());
      } on ServerException catch (e) {
        return Left(ServerFailure(e.message));
      }
    } else {
      final local = await localDataSource.getSchool(id);
      return local != null 
        ? Right(local) 
        : Left(NetworkFailure('No internet'));
    }
  }
}
```

### DTO to Entity Mapping

```dart
// Data layer
class SchoolDTO {
  final String id;
  final String name;
  final double? overall_rating;
  
  SchoolDTO.fromJson(Map<String, dynamic> json)
      : id = json['id'],
        name = json['name'],
        overall_rating = json['overall_rating']?.toDouble();
  
  School toEntity() {
    return School(
      id: id,
      name: name,
      overallRating: overall_rating,
    );
  }
}
```

---

## Dependency Injection & Composition Root

### Composition Root (App Start)

**Flutter (Riverpod):**
```dart
// lib/core/di/injection_container.dart
@riverpod
ApiClient apiClient(ApiClientRef ref) {
  return ApiClient(ref.watch(dioProvider));
}

@riverpod
SchoolRepository schoolRepository(SchoolRepositoryRef ref) {
  return SchoolRepositoryImpl(
    remoteDataSource: ref.watch(schoolRemoteDataSourceProvider),
    localDataSource: ref.watch(schoolLocalDataSourceProvider),
    networkInfo: ref.watch(networkInfoProvider),
  );
}

// lib/main.dart
void main() {
  runApp(
    ProviderScope(
      child: MyApp(),
    ),
  );
}
```

**iOS (Swift - Protocol-based):**
```swift
// Composition root in AppDelegate
class AppContainer {
    lazy var apiClient: APIClient = {
        APIClientImpl()
    }()
    
    lazy var schoolRepository: SchoolRepository = {
        SchoolRepositoryImpl(
            remoteDataSource: SchoolRemoteDataSource(apiClient: apiClient),
            localDataSource: SchoolLocalDataSource()
        )
    }()
}
```

**Android (Kotlin - Hilt/Dagger):**
```kotlin
@Module
@InstallIn(SingletonComponent::class)
object AppModule {
    @Provides
    fun provideApiClient(): ApiClient = ApiClientImpl()
    
    @Provides
    fun provideSchoolRepository(
        remote: SchoolRemoteDataSource,
        local: SchoolLocalDataSource
    ): SchoolRepository = SchoolRepositoryImpl(remote, local)
}
```

---

## State Management & MVVM

### ViewModel Pattern

**Flutter (Riverpod):**
```dart
@riverpod
class SchoolDetailViewModel extends _$SchoolDetailViewModel {
  @override
  FutureOr<SchoolDetailState> build(String schoolId) async {
    await loadSchool();
    return const SchoolDetailState.loading();
  }
  
  Future<void> loadSchool() async {
    state = const AsyncValue.loading();
    final useCase = ref.read(getSchoolDetailUseCaseProvider);
    final result = await useCase.execute(schoolId);
    result.fold(
      (failure) => state = AsyncValue.error(failure, StackTrace.current),
      (school) => state = AsyncValue.data(SchoolDetailState.loaded(school)),
    );
  }
}
```

**iOS (Swift - Combine):**
```swift
@MainActor
class SchoolDetailViewModel: ObservableObject {
    @Published var state: SchoolDetailState = .loading
    private let useCase: GetSchoolDetailUseCase
    
    func loadSchool(id: String) {
        state = .loading
        Task {
            do {
                let school = try await useCase.execute(id: id)
                state = .loaded(school)
            } catch {
                state = .error(error.localizedDescription)
            }
        }
    }
}
```

**One-way Data Flow:**
1. View → ViewModel.action()
2. ViewModel → UseCase.execute()
3. UseCase → Repository
4. Result flows back: Repository → UseCase → ViewModel → View

**Side Effects:**
- Navigation: ViewModel emits event, View handles routing
- Dialogs: ViewModel emits UI event, View shows dialog
- Analytics: ViewModel logs to analytics service

---

## Networking, Caching & Offline

### Networking Layer

**API Client with Interceptors:**
```dart
class ApiClient {
  final Dio dio;
  
  ApiClient(this.dio) {
    dio.interceptors.addAll([
      AuthInterceptor(),
      ErrorInterceptor(),
      RetryInterceptor(maxRetries: 3),
      LoggingInterceptor(),
    ]);
  }
  
  Future<Response> get(String path) => dio.get(path);
}
```

### Caching Strategy

**Three-Tier Cache:**
1. **Memory**: Hot data (current screen), TTL 5 minutes
2. **Local DB**: Recent data (SQLite/Hive), TTL 24 hours
3. **Network**: Fresh data (API)

**Repository Cache Logic:**
```dart
Future<Either<Failure, School>> getSchoolDetail(String id) async {
  // 1. Check memory cache
  final cached = memoryCache.get<School>('school_$id');
  if (cached != null) return Right(cached);
  
  // 2. Check local DB
  if (!await networkInfo.isConnected) {
    final local = await localDataSource.getSchool(id);
    return local != null ? Right(local) : Left(NetworkFailure());
  }
  
  // 3. Fetch from network
  final dto = await remoteDataSource.getSchoolDetail(id);
  final school = dto.toEntity();
  memoryCache.set('school_$id', school);
  await localDataSource.cacheSchool(school);
  return Right(school);
}
```

### Offline Queue

```dart
class OfflineQueue {
  Future<void> queueOperation(OfflineOperation op) async {
    await database.offlineOperationsDao.insert(op);
  }
  
  Future<void> syncQueue() async {
    final operations = await database.offlineOperationsDao.getPending();
    for (final op in operations) {
      try {
        await executeOperation(op);
        await database.offlineOperationsDao.markCompleted(op.id);
      } catch (e) {
        await database.offlineOperationsDao.markFailed(op.id);
      }
    }
  }
}
```

---

## Concurrency & Background Tasks

### Threading Model

**Flutter:**
- Main isolate: UI thread
- Background isolates: Heavy computations
- `compute()` for CPU-intensive tasks
- `Isolate.spawn()` for long-running tasks

**iOS:**
- Main queue: UI updates
- Background queues: Network, database
- `async/await` with `Task` for concurrency

**Android:**
- Main thread: UI updates
- Background threads: Coroutines with `Dispatchers.IO`
- `WorkManager` for scheduled tasks

### Background Workers

**Flutter (Workmanager):**
```dart
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    await syncOfflineQueue();
    return Future.value(true);
  });
}
```

**Scheduled Sync:**
- Daily sync at 2 AM
- On app launch if >24 hours since last sync
- Manual sync via pull-to-refresh

---

## Testing Strategy

### Test Pyramid

```
        /\
       /  \      E2E Tests (5%)
      /____\
     /      \    Integration Tests (15%)
    /________\
   /          \   Unit Tests (80%)
  /____________\
```

### Unit Tests

**UseCase Test:**
```dart
test('returns School when repository succeeds', () async {
  when(mockRepository.getSchoolDetail('1'))
      .thenAnswer((_) async => Right(school));
  
  final result = await useCase.execute('1');
  
  expect(result, Right(school));
  verify(mockRepository.getSchoolDetail('1')).called(1);
});
```

**ViewModel Test:**
```dart
testWidgets('loads school on build', (tester) async {
  final container = ProviderContainer(
    overrides: [
      getSchoolDetailUseCaseProvider.overrideWithValue(mockUseCase),
    ],
  );
  
  final viewModel = container.read(
    schoolDetailViewModelProvider('1').notifier,
  );
  
  await viewModel.loadSchool();
  expect(container.read(schoolDetailViewModelProvider('1')).value,
         isA<SchoolDetailStateLoaded>());
});
```

### Integration Tests

```dart
testWidgets('school detail flow', (tester) async {
  await tester.pumpWidget(MyApp());
  await tester.tap(find.text('Schools'));
  await tester.pumpAndSettle();
  await tester.tap(find.byType(SchoolCard).first);
  await tester.pumpAndSettle();
  expect(find.text('School Name'), findsOneWidget);
});
```

### Test Matrix

| Layer | Test Type | Coverage Target |
|-------|-----------|----------------|
| Domain (UseCases) | Unit | >90% |
| Data (Repositories) | Unit | >85% |
| Presentation (ViewModels) | Unit | >80% |
| UI (Widgets) | Widget | >70% |
| Features | Integration | Critical flows |
| App | E2E | Smoke tests |

---

## CI/CD & Release Flow

### Build Matrix

**GitHub Actions:**
```yaml
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - run: flutter test
      - run: flutter analyze
  
  build-ios:
    runs-on: macos-latest
    steps:
      - run: flutter build ios --release
  
  build-android:
    runs-on: ubuntu-latest
    steps:
      - run: flutter build apk --release
```

### Testing Gates

1. Lint check
2. Unit tests (>80% coverage)
3. Widget tests
4. Integration tests (critical flows)
5. Build verification

### Release Flow

1. **Develop** → Feature branches merged
2. **Staging** → Automated tests pass
3. **Beta** → Internal testing (TestFlight/Internal Testing)
4. **Production** → Staged rollout (10% → 50% → 100%)

**Versioning:**
- Semantic versioning: `MAJOR.MINOR.PATCH`
- Build number auto-incremented
- Git tags for releases

---

## Security & Data Privacy

### Secrets Handling

- Environment variables in CI/CD
- Secure storage on device (Keychain/Keystore)
- Never commit secrets to repository
- Key rotation every 90 days

### Secure Storage

**Flutter:**
```dart
final storage = FlutterSecureStorage();
await storage.write(key: 'access_token', value: token);
```

**iOS:**
```swift
KeychainHelper.save(token, forKey: "access_token")
```

**Android:**
```kotlin
EncryptedSharedPreferences.getInstance().edit()
    .putString("access_token", token).apply()
```

### GDPR Compliance

- All data stored in UK
- No cross-border transfers
- User data deletion on request
- Anonymization of reviews (no user linkage)
- Privacy policy and consent management

### Encryption-at-Rest

- SQLCipher for local database
- Encrypt sensitive fields before storage
- TLS 1.3 for network communication

---

## Observability & Monitoring

### Logging Conventions

**Structured Logging:**
```dart
logger.info('Review submitted', {
  'review_id': review.id,
  'school_id': review.schoolId,
  'reviewer_type': review.reviewerType,
});
```

**Log Levels:**
- DEBUG: Development only
- INFO: User actions, business events
- WARNING: Recoverable errors
- ERROR: Exceptions, failures

### Metrics

- Screen views
- User actions (taps, submissions)
- Business events (review submitted, subscription purchased)
- Performance metrics (screen load time, API response time)

### Crash Reporting

**Firebase Crashlytics:**
```dart
FirebaseCrashlytics.instance.recordError(
  error,
  stackTrace,
  reason: 'Review submission failed',
  fatal: false,
);
```

### Tracing

- Trace ID in API requests
- Correlate client and server logs
- Performance traces for critical operations

---

## Migration & Incremental Adoption Plan

### Phased Approach

**Phase 1: Foundation (Week 1-2)**
- Set up modular structure
- Implement DI container
- Create network layer
- Migrate authentication feature

**Phase 2: Core Features (Week 3-4)**
- Migrate schools feature
- Migrate reviews feature
- Update navigation

**Phase 3: Remaining (Week 5-6)**
- Migrate subscriptions, surveys, admin
- Remove old code
- Performance optimization

### Migration Steps

1. Create feature module structure
2. Extract domain layer (entities, use cases, repository interfaces)
3. Extract data layer (repository implementations, DTOs)
4. Extract presentation layer (ViewModels, widgets)
5. Wire up DI
6. Test integration
7. Remove old code

### Minimal Disruption

- Keep old code running
- Implement new architecture alongside
- Switch feature by feature
- Use feature flags to toggle
- Maintain rollback plan

---

## Best Practices Checklist

### Architecture Compliance
- [ ] Clean Architecture layers separated
- [ ] MVVM pattern implemented
- [ ] Repository pattern used
- [ ] UseCases for business operations
- [ ] DTOs separate from Entities

### Code Quality
- [ ] >80% test coverage
- [ ] No linter errors
- [ ] All dependencies injected
- [ ] Error handling with Either/Result
- [ ] Immutable entities

### Performance
- [ ] Lazy loading implemented
- [ ] Pagination for lists
- [ ] Image optimization
- [ ] Memory leak detection
- [ ] Background tasks optimized

### Security
- [ ] Secure storage for tokens
- [ ] No secrets in code
- [ ] GDPR compliance verified
- [ ] TLS/certificate pinning

### Observability
- [ ] Analytics events logged
- [ ] Crash reporting configured
- [ ] Structured logging
- [ ] Performance monitoring

---

## Appendix

### Sample Folder Tree

```
lib/features/schools/
├── domain/
│   ├── entities/school.dart
│   ├── repositories/school_repository.dart
│   └── usecases/get_school_detail_usecase.dart
├── data/
│   ├── repositories/school_repository_impl.dart
│   ├── datasources/school_remote_datasource.dart
│   └── models/school_dto.dart
└── presentation/
    ├── screens/school_detail_screen.dart
    ├── viewmodels/school_detail_viewmodel.dart
    └── widgets/school_card.dart
```

### Sample DI Code

```dart
@riverpod
SchoolRepository schoolRepository(SchoolRepositoryRef ref) {
  return SchoolRepositoryImpl(
    remoteDataSource: ref.watch(schoolRemoteDataSourceProvider),
    localDataSource: ref.watch(schoolLocalDataSourceProvider),
    networkInfo: ref.watch(networkInfoProvider),
  );
}
```

### Sample UseCase Skeleton

```dart
class GetSchoolDetailUseCase {
  final SchoolRepository repository;
  
  GetSchoolDetailUseCase(this.repository);
  
  Future<Either<Failure, School>> execute(String id) async {
    return await repository.getSchoolDetail(id);
  }
}
```

### Mermaid Diagram

```mermaid
graph LR
    A[View] --> B[ViewModel]
    B --> C[UseCase]
    C --> D[Repository]
    D --> E[Data Source]
    E --> F[API/DB]
```

---

**Architecture doc generated on: 2025-01-02**
