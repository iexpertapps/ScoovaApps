# Scoova Flutter Component Library

A comprehensive, token-based component library for the Scoova mobile app, following Airbnb design principles, Apple HIG, and Android Material Design guidelines.

## Table of Contents

- [Overview](#overview)
- [Design System](#design-system)
- [Components](#components)
- [Usage Examples](#usage-examples)
- [Theme System](#theme-system)
- [Testing](#testing)

## Overview

This component library provides reusable, scalable, and maintainable UI components built on a token-based design system. All components follow these principles:

- **Token-based styling**: All colors, spacing, typography, and other design tokens come from the theme system
- **No inline styles**: Components expose props; styling comes from tokens
- **Platform-aware**: Respects iOS and Android conventions
- **Accessible**: WCAG 2.1 AA compliant with proper semantic labels
- **Fully tested**: Unit and widget tests for all components

## Design System

### Design Tokens

All design tokens are defined in `/lib/theme/`:

- **Colors** (`colors.dart`): Primary, neutral, semantic colors
- **Spacing** (`spacing.dart`): 4/8pt grid system
- **Typography** (`typography.dart`): Font sizes, weights, line heights
- **Radius** (`radius.dart`): Border radius values
- **Elevation** (`elevation.dart`): Shadows and elevation
- **Motion** (`motion.dart`): Animation durations and easing

### Theme

The main theme is defined in `app_theme.dart` and can be applied to your app:

```dart
MaterialApp(
  theme: AppTheme.lightTheme,
  // ...
)
```

## Components

### Buttons

#### AppButton

Primary, secondary, and text button variants with loading states.

```dart
AppButton(
  label: 'Submit',
  variant: ButtonVariant.primary,
  size: ButtonSize.medium,
  onPressed: () {},
  isLoading: false,
  icon: Icon(Icons.send),
)
```

**Props:**
- `label`: String (required)
- `variant`: ButtonVariant (primary | secondary | text)
- `size`: ButtonSize (large | medium | small)
- `onPressed`: VoidCallback?
- `isLoading`: bool
- `icon`: Widget?

#### AppIconButton

Icon-only button with minimum touch target (44x44pt).

```dart
AppIconButton(
  icon: Icons.favorite,
  onPressed: () {},
  tooltip: 'Like',
)
```

### Inputs

#### AppTextField

Text input with label, error states, and validation.

```dart
AppTextField(
  label: 'Email',
  hint: 'Enter your email',
  errorText: 'Invalid email',
  onChanged: (value) {},
  prefixIcon: Icon(Icons.email),
)
```

#### AppSearchField

Search input with clear button.

```dart
AppSearchField(
  hint: 'Search schools...',
  onChanged: (value) {},
)
```

### Cards

#### AppCard

Base card component with variants (elevated, outlined, flat).

```dart
AppCard(
  variant: CardVariant.elevated,
  onTap: () {},
  child: Text('Card content'),
)
```

#### SchoolCard

Specialized card for displaying school information.

```dart
SchoolCard(
  school: schoolModel,
  onTap: () {},
  onFollow: () {},
)
```

#### ReviewCard

Card for displaying reviews with truncation and locked state.

```dart
ReviewCard(
  review: reviewModel,
  isLocked: false,
  onUnlock: () {},
)
```

#### PeopleCard

Card for displaying people profiles.

```dart
PeopleCard(
  name: 'John Doe',
  role: 'Principal',
  schoolName: 'International School',
  onTap: () {},
)
```

### Navigation

#### AppAppBar

Custom app bar following platform conventions.

```dart
AppAppBar(
  title: 'Home',
  actions: [
    AppIconButton(icon: Icons.search, onPressed: () {}),
  ],
)
```

#### AppBottomNav

Bottom navigation bar with badge support.

```dart
AppBottomNav(
  items: [
    BottomNavItem(label: 'Home', icon: Icons.home),
    BottomNavItem(label: 'Search', icon: Icons.search),
  ],
  currentIndex: 0,
  onTap: (index) {},
  badgeCounts: {2: 3},
)
```

#### AppTabs

Horizontal scrollable tabs with underline indicator.

```dart
AppTabs(
  tabs: ['All', 'Schools', 'Reviews'],
  selectedIndex: 0,
  onTap: (index) {},
)
```

### Badges & Chips

#### AppBadge

Badge component with variants.

```dart
AppBadge(
  label: 'New',
  variant: BadgeVariant.primary,
)
```

#### AppChip

Chip component for filters and tags.

```dart
AppChip(
  label: 'IB Program',
  variant: ChipVariant.filter,
  selected: true,
  onTap: () {},
)
```

### Loaders

#### AppLoader

Circular progress indicator.

```dart
AppLoader(
  size: 24.0,
  color: AppColors.primary500,
)
```

#### AppSkeleton

Shimmer loading skeleton.

```dart
AppSkeleton(
  width: 200,
  height: 20,
  borderRadius: 8.0,
)
```

### Modals

#### AppModal

Bottom sheet or dialog modal.

```dart
// Bottom sheet
AppModal.showBottomSheet(
  context: context,
  title: 'Settings',
  child: SettingsContent(),
)

// Dialog
AppModal.showAsDialog(
  context: context,
  title: 'Confirm',
  child: ConfirmContent(),
)
```

#### AppConfirmDialog

Confirmation dialog.

```dart
AppConfirmDialog.show(
  context: context,
  title: 'Delete',
  message: 'Are you sure?',
).then((confirmed) {
  if (confirmed == true) {
    // Delete
  }
})
```

### Typography

Typography widgets for consistent text styling.

```dart
AppH1Text(text: 'Heading 1')
AppH4Text(text: 'Heading 4')
AppBodyText(text: 'Body text')
AppCaptionText(text: 'Caption')
```

### Lists

#### AppListItem

List item with leading, trailing, and subtitle.

```dart
AppListItem(
  title: 'Item Title',
  subtitle: 'Subtitle',
  leading: Icon(Icons.school),
  trailing: Icon(Icons.chevron_right),
  onTap: () {},
)
```

## Usage Examples

### Complete Form Example

```dart
class LoginForm extends StatefulWidget {
  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AppTextField(
          label: 'Email',
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
        ),
        SizedBox(height: AppSpacing.spacing4),
        AppTextField(
          label: 'Password',
          controller: _passwordController,
          obscureText: true,
        ),
        SizedBox(height: AppSpacing.spacing6),
        AppButton(
          label: 'Login',
          onPressed: _isLoading ? null : _handleLogin,
          isLoading: _isLoading,
        ),
      ],
    );
  }

  void _handleLogin() {
    setState(() => _isLoading = true);
    // Login logic
  }
}
```

### Card List Example

```dart
ListView.builder(
  itemCount: schools.length,
  itemBuilder: (context, index) {
    return SchoolCard(
      school: schools[index],
      onTap: () => navigateToSchoolDetail(schools[index].id),
      onFollow: () => toggleFollow(schools[index].id),
    );
  },
)
```

## Theme System

### Using Design Tokens

Always use design tokens instead of hardcoded values:

```dart
// ✅ Correct
Container(
  padding: AppSpacing.all(AppSpacing.spacing4),
  decoration: BoxDecoration(
    color: AppColors.primary500,
    borderRadius: AppRadius.all(AppRadius.medium),
  ),
)

// ❌ Wrong
Container(
  padding: EdgeInsets.all(16),
  decoration: BoxDecoration(
    color: Color(0xFF0EA5E9),
    borderRadius: BorderRadius.circular(8),
  ),
)
```

### Customizing Colors

```dart
// Use token getter
AppColors.get('primary.500')

// Or direct access
AppColors.primary500
```

### Customizing Spacing

```dart
// Use token getter
AppSpacing.get('spacing.4')

// Or direct access
AppSpacing.spacing4

// Helper methods
AppSpacing.all(AppSpacing.spacing4)
AppSpacing.symmetric(horizontal: AppSpacing.spacing4)
```

## Testing

All components include test stubs in `/test/components/`. Run tests with:

```bash
flutter test
```

### Example Test

```dart
testWidgets('AppButton calls onPressed when tapped', (tester) async {
  bool wasPressed = false;
  
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: AppButton(
          label: 'Test',
          onPressed: () => wasPressed = true,
        ),
      ),
    ),
  );

  await tester.tap(find.text('Test'));
  expect(wasPressed, isTrue);
});
```

## Component Architecture

Components follow atomic design principles:

- **Atoms**: Buttons, inputs, icons, labels
- **Molecules**: Form fields, search bars, list items
- **Organisms**: SchoolCard, ReviewCard, FilterSheet
- **Screens**: Built using component composition

## Best Practices

1. **Always use tokens**: Never hardcode colors, spacing, or typography
2. **Compose components**: Build complex components from simpler ones
3. **Use semantic names**: Name components based on purpose, not appearance
4. **Handle all states**: Loading, error, empty, and success states
5. **Test thoroughly**: Write tests for all component variants and interactions
6. **Document props**: Include clear documentation for all component props

## Importing Components

Import all components from the main export:

```dart
import 'package:scoova_mobile/components/components.dart';
```

Or import specific components:

```dart
import 'package:scoova_mobile/components/buttons/app_button.dart';
```

## Importing Theme

Import all theme tokens:

```dart
import 'package:scoova_mobile/theme/theme.dart';
```

## Support

For questions or issues, refer to:
- Design system documentation: `frontend.md`
- Component examples: Each component includes an `Example` widget
- Test files: `/test/components/`

