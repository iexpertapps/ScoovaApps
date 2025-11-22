# Scoova Flutter Project – Cursor Workflow Guide

## Overview

This document defines the development workflow for the Scoova Flutter mobile application. It provides a structured approach for implementing features, ensuring consistency, maintainability, and alignment with project requirements.

## Workflow Diagram

```
                ┌─────────────────────┐
                │   Reference Files    │
                │---------------------│
                │ @srs.md             │
                │ @feature-implementation.md │
                │ @modules.md         │
                └─────────┬───────────┘
                          │
                          ▼
                ┌─────────────────────┐
                │ Components Library  │
                │---------------------│
                │ Buttons, Cards,     │
                │ Inputs, Modals,     │
                │ Lists, Navigation,  │
                │ Loaders, Tags,      │
                │ Theme files         │
                └─────────┬───────────┘
                          │
                          ▼
                ┌─────────────────────┐
                │ Screens / Modules   │
                │---------------------│
                │ Auth, Dashboard,    │
                │ School Profile,     │
                │ People Profile,     │
                │ Survey, Subscription│
                │ Admin, User Profile │
                └─────────┬───────────┘
                          │
                          ▼
                ┌─────────────────────┐
                │ ViewModels / BLoCs  │
                │---------------------│
                │ State Management    │
                │ API Calls (Live)    │
                │ Error Handling      │
                │ Loading & Caching   │
                └─────────┬───────────┘
                          │
                          ▼
                ┌─────────────────────┐
                │ Live API Integration│
                │---------------------│
                │ Follows @API_COLLECTION.md │
                │ Authentication       │
                │ Requests / Responses │
                │ Device Registration, │
                │ Reviews, Location,   │
                │ Deep Linking         │
                └─────────┬───────────┘
                          │
                          ▼
                ┌─────────────────────┐
                │ Unit & Widget Tests │
                │---------------------│
                │ Mock APIs           │
                │ Success / Error /   │
                │ Loading / Empty     │
                │ Coverage for all    │
                │ screens/modules     │
                └─────────────────────┘
```

## Workflow Layers

### 1. Reference Files Layer

**Purpose:** Source of truth for requirements, features, and module definitions.

**Files:**
- `srs.md` - Software Requirements Specification
- `.cursor/feature-implementation.md` - Feature-specific implementation guidelines
- `modules.md` - Complete module breakdown and architecture

**Usage:**
- **ALWAYS** consult these files before implementing any feature
- Verify requirements match SRS specifications
- Check feature-implementation.md for specific rules (e.g., anonymous reviews, moderation)
- Review modules.md for module structure and dependencies

**Key Points:**
- Reviews are anonymous and cannot be edited/deleted by users
- All reviews require moderation before publishing
- People reviews cannot use long form
- School subscriptions are separate "Institution" tier
- Location search requires lat/long and returns distance

### 2. Components Library Layer

**Purpose:** Reusable UI components used across all screens.

**Location:** `lib/components/`

**Component Categories:**

#### Buttons
- `PrimaryButton` - Main action buttons
- `SecondaryButton` - Secondary actions
- `IconButton` - Icon-only buttons
- `app_button.dart` - Base button component

#### Cards
- `SchoolCard` - School profile cards
- `ReviewCard` - Review display cards
- `PeopleCard` - People profile cards
- `app_card.dart` - Base card component

#### Inputs
- `TextInput` - Standard text input
- `PasswordInput` - Password field with visibility toggle
- `SearchInput` - Search field with icon
- `app_text_field.dart` - Base text field

#### Navigation
- `AppBarWidget` - Custom app bar
- `BottomNavigationBarWidget` - Bottom navigation
- `TabsWidget` - Tab navigation
- `app_app_bar.dart`, `app_bottom_nav.dart`, `app_tabs.dart` - Base components

#### Loaders
- `LoadingSpinner` - Circular progress indicator
- `CardSkeleton` - Skeleton loading for cards
- `app_loader.dart`, `app_skeleton.dart` - Base loaders

#### Modals
- `ConfirmationDialog` - Confirmation dialogs
- `InfoDialog` - Information dialogs
- `app_modal.dart` - Base modal component

#### Lists
- `SchoolListItem` - School list items
- `ReviewListItem` - Review list items
- `PeopleListItem` - People list items
- `app_list_item.dart` - Base list item

#### Tags & Badges
- `AppBadge` - Status badges
- `AppChip` - Tag chips
- `Badge.dart`, `TagChip.dart` - Additional badge components

#### Typography
- `app_text.dart` - Text component with theme
- `section_header.dart` - Section headers

#### Feedback
- `app_toast.dart` - Toast notifications
- `empty_state.dart` - Empty state displays

**Theme Files:**
- `lib/theme/colors.dart` - Color tokens
- `lib/theme/typography.dart` - Typography styles
- `lib/theme/spacing.dart` - Spacing tokens (4/8pt grid)
- `lib/theme/elevation.dart` - Shadow/elevation tokens
- `lib/theme/radius.dart` - Border radius tokens
- `lib/theme/motion.dart` - Animation tokens
- `lib/core/theme/app_theme.dart` - Complete theme configuration

**Usage:**
- **ALWAYS** use components from the library instead of creating new ones
- Check `lib/components/README.md` for component documentation
- Follow theme tokens for consistent styling
- Use spacing tokens (multiples of 4/8) for layout

### 3. Screens / Modules Layer

**Purpose:** Feature screens and UI modules.

**Location:** `lib/features/{feature}/presentation/screens/`

**Module Structure:**
Each feature follows Clean Architecture:

```
lib/features/{feature}/
├── domain/
│   ├── entities/          # Business entities
│   ├── repositories/       # Repository interfaces
│   └── usecases/           # Use cases
├── data/
│   ├── models/             # DTOs
│   ├── datasources/        # Remote/Local data sources
│   └── repositories/        # Repository implementations
└── presentation/
    ├── bloc/               # BLoC state management
    └── screens/            # UI screens
```

**Available Modules:**
- **Auth** - Authentication (onboarding, login, registration)
- **Dashboard** - Main dashboard and lists
- **Schools** - School profiles, search, claims
- **People** - People profiles and search
- **Reviews** - Review submission and display
- **Surveys** - Survey creation and responses
- **Subscriptions** - Subscription management
- **Admin** - Admin dashboard and moderation
- **Profile** - User profile management
- **Notifications** - Notification handling
- **Devices** - Device registration
- **App Config** - App configuration

**Screen Implementation Guidelines:**
1. Use components from the Components Library
2. Connect to BLoC for state management
3. Handle loading, error, and empty states
4. Follow theme tokens for styling
5. Implement proper navigation
6. Add proper error handling

### 4. ViewModels / BLoCs Layer

**Purpose:** State management, business logic, and API orchestration.

**Location:** `lib/features/{feature}/presentation/bloc/`

**Architecture Pattern:**
- **BLoC (Business Logic Component)** for state management
- **Clean Architecture** with Use Cases
- **Repository Pattern** for data access

**BLoC Structure:**
```dart
// Events
abstract class FeatureEvent {}

// States
abstract class FeatureState {}

// BLoC
class FeatureBloc extends Bloc<FeatureEvent, FeatureState> {
  final UseCase useCase;
  // ...
}
```

**Responsibilities:**
- **State Management** - Manage UI state (loading, success, error, empty)
- **API Calls** - Orchestrate API calls through use cases
- **Error Handling** - Handle and transform errors for UI
- **Loading States** - Manage loading indicators
- **Caching** - Handle local caching when applicable

**Dependency Injection:**
All BLoCs registered in `lib/core/di/injection.dart`:
- Use `getIt.registerFactory<Bloc>()` for BLoCs
- Inject use cases, not repositories directly
- Register all dependencies in `configureDependencies()`

**Error Handling:**
- Use `Result<T>` type for operations
- Transform domain errors to user-friendly messages
- Handle network errors gracefully
- Show appropriate error states in UI

### 5. Live API Integration Layer

**Purpose:** Integration with live backend APIs.

**Location:** 
- API Services: `lib/data/api_services/`
- API Client: `lib/core/network/api_client.dart`

**Reference:** `API_COLLECTION.md` - Complete API specification

**API Service Structure:**
```dart
@RestApi()
abstract class FeatureAPI {
  @GET('/endpoint')
  Future<ResponseModel> getData();
  
  @POST('/endpoint')
  Future<ResponseModel> postData(@Body() RequestModel body);
}
```

**Key Endpoints:**
- **Authentication** - Login, register, logout, token refresh
- **Device Registration** - Register device for push notifications
- **Reviews** - Submit anonymous reviews, get reviews
- **Location** - Search schools/people by location
- **Deep Linking** - Handle deep links
- **Subscriptions** - Manage subscriptions
- **Surveys** - Create and submit surveys
- **Admin** - Moderation endpoints

**API Integration Guidelines:**
1. **ALWAYS** follow `API_COLLECTION.md` for endpoint specifications
2. Use Retrofit for API service generation
3. Implement proper authentication headers via `TokenManager`
4. Handle rate limiting (e.g., 5 reviews/hour for anonymous)
5. Implement retry logic for network failures
6. Use proper error models from API responses

**Authentication:**
- Token stored in secure storage via `TokenManager`
- Auto-injected via `ApiClient` interceptor
- Handle token refresh automatically
- Support anonymous endpoints (no auth required)

**Request/Response Models:**
- Use code generation (`build_runner`) for JSON serialization
- Models in `lib/domain/models/` or `lib/features/{feature}/data/models/`
- Follow API response structure exactly

### 6. Unit & Widget Tests Layer

**Purpose:** Comprehensive test coverage for all modules.

**Location:** `test/`

**Test Structure:**
```
test/
├── components/          # Component widget tests
├── features/            # Feature tests
│   ├── {feature}/
│   │   ├── bloc/        # BLoC unit tests
│   │   ├── screens/     # Screen widget tests
│   │   └── usecases/    # Use case unit tests
├── data/                # API service tests
└── domain/              # Model tests
```

**Test Types:**

#### Unit Tests
- **BLoC Tests** - Test state transitions, events, error handling
- **Use Case Tests** - Test business logic
- **Repository Tests** - Test data access logic
- **Model Tests** - Test serialization/deserialization

#### Widget Tests
- **Component Tests** - Test reusable components
- **Screen Tests** - Test screen rendering and interactions
- **Integration Tests** - Test feature flows

**Mocking:**
- Mock API services using `Mockito` or `mocktail`
- Mock repositories for use case tests
- Mock BLoCs for screen tests
- Use `TestWidgetsFlutterBinding` for widget tests

**Test Scenarios:**
For each feature, test:
- **Success State** - Happy path with valid data
- **Error State** - Network errors, validation errors
- **Loading State** - Loading indicators
- **Empty State** - No data scenarios
- **Edge Cases** - Boundary conditions

**Test Coverage Goals:**
- Minimum 80% code coverage
- All BLoCs must have tests
- All use cases must have tests
- Critical screens must have widget tests
- All API services must have tests

## Implementation Workflow

### Step 1: Read Reference Files
1. Check `srs.md` for requirements
2. Review `.cursor/feature-implementation.md` for feature rules
3. Check `modules.md` for module structure
4. Review `API_COLLECTION.md` for API endpoints

### Step 2: Use Components Library
1. Check existing components in `lib/components/`
2. Use theme tokens from `lib/theme/`
3. Reuse existing components instead of creating new ones
4. Follow component patterns and styling

### Step 3: Create/Update Screens
1. Create screen in `lib/features/{feature}/presentation/screens/`
2. Use components from library
3. Connect to BLoC for state management
4. Implement loading, error, and empty states
5. Add navigation

### Step 4: Implement BLoC/ViewModels
1. Create BLoC in `lib/features/{feature}/presentation/bloc/`
2. Define events and states
3. Implement use cases (domain layer)
4. Implement repository (data layer)
5. Register in dependency injection
6. Handle errors and loading states

### Step 5: Integrate Live APIs
1. Create/update API service in `lib/data/api_services/`
2. Follow `API_COLLECTION.md` specifications
3. Generate code with `build_runner`
4. Implement data sources and repositories
5. Test API integration

### Step 6: Write Tests
1. Write BLoC unit tests
2. Write use case tests
3. Write widget tests for screens
4. Write API service tests
5. Ensure coverage for all scenarios

## Best Practices

### Code Organization
- Follow Clean Architecture principles
- Keep features independent
- Use dependency injection for all dependencies
- Follow Dart/Flutter style guide

### State Management
- Use BLoC for all state management
- Keep BLoCs focused on single responsibility
- Use use cases for business logic
- Handle all error states

### API Integration
- Always follow `API_COLLECTION.md`
- Use Retrofit for API services
- Implement proper error handling
- Handle authentication automatically

### Testing
- Write tests alongside code
- Mock external dependencies
- Test all states (loading, success, error, empty)
- Maintain high test coverage

### UI/UX
- Use components from library
- Follow theme tokens
- Implement proper loading states
- Show user-friendly error messages
- Handle empty states gracefully

## Quick Reference

### File Locations
- **Reference Files:** Root directory (`srs.md`, `modules.md`, `API_COLLECTION.md`)
- **Components:** `lib/components/`
- **Screens:** `lib/features/{feature}/presentation/screens/`
- **BLoCs:** `lib/features/{feature}/presentation/bloc/`
- **API Services:** `lib/data/api_services/`
- **DI:** `lib/core/di/injection.dart`
- **Theme:** `lib/theme/` and `lib/core/theme/`
- **Tests:** `test/`

### Key Commands
```bash
# Install dependencies
flutter pub get

# Generate code (models, API services)
flutter pub run build_runner build --delete-conflicting-outputs

# Run tests
flutter test

# Run app
flutter run
```

### Important Reminders
- ✅ Reviews are anonymous and cannot be edited/deleted by users
- ✅ All reviews require moderation before publishing
- ✅ People reviews cannot use long form
- ✅ School subscriptions are separate "Institution" tier
- ✅ Location search requires lat/long and returns distance
- ✅ Always follow `API_COLLECTION.md` for API endpoints
- ✅ Use components from library, don't create new ones
- ✅ Follow Clean Architecture patterns
- ✅ Write tests for all features

## Conclusion

This workflow ensures:
- **Consistency** - All features follow the same structure
- **Maintainability** - Clear separation of concerns
- **Testability** - Easy to test each layer independently
- **Scalability** - Easy to add new features
- **Alignment** - Always aligned with requirements and API specs

Follow this workflow for all feature implementations to maintain code quality and project consistency.

