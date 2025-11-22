# Component Library Mapping

## Current Implementation vs Requested Structure

### Theme Files
| Requested | Current | Status |
|-----------|---------|--------|
| `colors.dart` | ✅ `colors.dart` | Exists |
| `typography.dart` | ✅ `typography.dart` | Exists |
| `spacing.dart` | ✅ `spacing.dart` | Exists |
| `shadows.dart` | `elevation.dart` | Needs alias/wrapper |
| `radii.dart` | `radius.dart` | Needs alias/wrapper |

### Buttons
| Requested | Current | Status |
|-----------|---------|--------|
| `PrimaryButton.dart` | `app_button.dart` (variant) | Needs wrapper |
| `SecondaryButton.dart` | `app_button.dart` (variant) | Needs wrapper |
| `IconButton.dart` | ✅ `icon_button.dart` | Exists, needs rename |

### Inputs
| Requested | Current | Status |
|-----------|---------|--------|
| `TextInput.dart` | ✅ `app_text_field.dart` | Exists, needs wrapper |
| `PasswordInput.dart` | `app_text_field.dart` (obscureText) | Needs wrapper |
| `SearchInput.dart` | ✅ `search_field.dart` | Exists, needs rename |

### Cards
| Requested | Current | Status |
|-----------|---------|--------|
| `SchoolCard.dart` | ✅ `school_card.dart` | Exists, needs rename |
| `ReviewCard.dart` | ✅ `review_card.dart` | Exists, needs rename |
| `PeopleCard.dart` | ✅ `people_card.dart` | Exists, needs rename |

### Lists
| Requested | Current | Status |
|-----------|---------|--------|
| `SchoolListItem.dart` | `app_list_item.dart` (generic) | Needs specialized |
| `PeopleListItem.dart` | `app_list_item.dart` (generic) | Needs specialized |
| `ReviewListItem.dart` | `app_list_item.dart` (generic) | Needs specialized |

### Modals
| Requested | Current | Status |
|-----------|---------|--------|
| `ConfirmationDialog.dart` | `app_modal.dart` (AppConfirmDialog) | Needs wrapper |
| `InfoDialog.dart` | ❌ | Missing - needs creation |

### Navigation
| Requested | Current | Status |
|-----------|---------|--------|
| `AppBarWidget.dart` | ✅ `app_app_bar.dart` | Exists, needs rename |
| `BottomNavigationBarWidget.dart` | ✅ `app_bottom_nav.dart` | Exists, needs rename |
| `TabsWidget.dart` | ✅ `app_tabs.dart` | Exists, needs rename |

### Loaders
| Requested | Current | Status |
|-----------|---------|--------|
| `LoadingSpinner.dart` | ✅ `app_loader.dart` | Exists, needs rename |
| `CardSkeleton.dart` | ✅ `app_skeleton.dart` (AppCardSkeleton) | Exists, needs wrapper |

### Tags/Badges
| Requested | Current | Status |
|-----------|---------|--------|
| `Badge.dart` | ✅ `app_badge.dart` | Exists, needs rename |
| `TagChip.dart` | ✅ `app_chip.dart` | Exists, needs rename |

## Strategy

We'll create wrapper components with the requested PascalCase naming that use our existing snake_case implementations internally. This maintains:
- ✅ Single source of truth (existing components)
- ✅ Requested naming convention
- ✅ No code duplication
- ✅ Easy maintenance

