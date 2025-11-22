# Build Runner Fix - MultipartFile Issue

## Problem
Retrofit code generator was failing with:
```
Exception: toJson() method have to add to MultipartFile
```

This occurred because Retrofit's code generator cannot serialize `MultipartFile` objects.

## Solution ✅

### 1. Removed MultipartFile from Retrofit API
- Removed `sendCsv` method from `SurveyAPI` (Retrofit-generated)
- This method used `@Part() MultipartFile` which caused the error

### 2. Created Manual Implementation
- Created `SurveyAPIManual` class for file uploads
- Uses `FormData` directly with `ApiClient`
- Properly handles multipart/form-data requests

### 3. Updated Dependency Injection
- Registered `SurveyAPIManual` in DI container
- Updated `SurveyBloc` to use both `SurveyAPI` and `SurveyAPIManual`

### 4. Updated SurveyBloc
- Now accepts both `SurveyAPI` and `SurveyAPIManual`
- Uses `SurveyAPIManual.sendCsv()` for file uploads

## Files Changed

1. ✅ `survey_api_service.dart` - Removed problematic `sendCsv` method
2. ✅ `survey_api_service_manual.dart` - New manual implementation
3. ✅ `survey_bloc.dart` - Updated to use manual implementation
4. ✅ `injection.dart` - Registered `SurveyAPIManual`

## Code Generation Now Works

The build_runner should now work without errors:

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

## Usage

The `sendCsv` method is now available through `SurveyAPIManual`:

```dart
final surveyAPIManual = getIt<SurveyAPIManual>();
final result = await surveyAPIManual.sendCsv(surveyId, csvFile);
```

Or through the BLoC:

```dart
context.read<SurveyBloc>().add(
  SendSurveyEvent(
    surveyId: surveyId,
    csvFile: multipartFile,
  ),
);
```

## Status

✅ **Fixed** - Code generation should now work without errors!

