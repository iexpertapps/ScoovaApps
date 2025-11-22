# .cursor/rules — Scoova Mobile Design System (Version 2.1)

## RuleSet: Frontend Architecture & Design Tokens

### 1. Core Engineering Rules
- **No inline styling anywhere in the codebase.** All spacing, colors, typography, radius, elevation, motion must reference tokens.
- **All UI is component-driven.** Developers must use atoms → molecules → organisms → screens.
- **Every component must expose props only.** No internal hardcoded visuals.
- **Design tokens are the single source of truth.** No hex values, font sizes, radius, shadows, or spacing outside the token system.
- **Platform differences (iOS/Android) must use platform wrappers, not per-component hacks.**
- **All strings must come from localization files.** No hardcoded text.
- **All components must support dynamic type (0.5x–2.0x).**
- **All touch targets must meet minimum 44×44pt.**
- **Dark mode-ready: tokens should be invertible.** No component uses fixed dark/light values.

---

## 2. Design Tokens — Required Structure

### 2.1 Color Tokens
```
color.primary.500
color.primary.700
color.neutral.0
color.neutral.200
color.neutral.500
color.neutral.800
color.error.500
color.success.500
```
**Rules:**
- Never use raw hex values.
- Colors must be platform-consistent (iOS/Android).
- New color tokens require design approval.
- Deprecated tokens must be marked: `color.deprecated.<name>`.

### 2.2 Typography Tokens
```
text.h1
text.h4
text.body
text.caption
text.button
```
**Rules:**
- Font sizes & line heights must be token-based.
- No `TextStyle(...)` inline definitions.
- Truncation rules: max 2 lines unless specified.
- All text must scale with `MediaQuery.textScaleFactor`.

### 2.3 Spacing Tokens (4/8pt grid)
```
spacing.1 = 4
spacing.2 = 8\spacing.4 = 16
spacing.6 = 24
spacing.8 = 32
```
**Rules:**
- Always use 4pt or 8pt multiples.
- Complex layouts must reference spacing tokens.
- No custom EdgeInsets with numeric values.

### 2.4 Radius Tokens
```
radius.small = 4
radius.medium = 8
radius.large = 12
radius.full = 9999
```
**Rules:** No hardcoded corner radius.

### 2.5 Elevation Tokens
```
elevation.1
 e.g. iOS shadow: 0 1 3 rgba(0,0,0,0.12) / Android 2dp
elevation.2
 e.g. iOS 0 3 6 / Android 4dp
elevation.3
 e.g. iOS 0 10 20 / Android 8dp
```

### 2.6 Motion Tokens
```
motion.fast = 150ms\motion.medium = 300ms
motion.slow = 500ms
```
**Rules:**
- Motion must respect platform easing.
- Honor system "Reduce Motion".

---

## 3. Component Architecture Rules

### 3.1 Hierarchy
```
Screens → Organisms → Molecules → Atoms
```

### 3.2 Required 
Every component must:
- Use tokens for every visual attribute.
- Expose props (strings, booleans, callbacks, enums).
- Avoid internal logic that alters design.
- Support accessibility semantics.

### 3.3 Variant Structure
- `ButtonVariant.primary | secondary | text`
- `CardVariant.elevated | outlined | flat`
- Chips, tags, badges must follow variant enums.

### 3.4 Component Patterns
**Buttons**
- Token-driven padding, radius, background.
- All states required: default, pressed, disabled, loading.
- Loading state replaces label with spinner.

**Inputs**
- Label > field > helper/error structure.
- Border color strictly token-based.

**Cards**
- Must use radius.large.
- Must support elevated/outlined/flat.

**SchoolCard / ReviewCard (Organisms)**
- Must compose smaller components.
- No inline styles.
- ReviewCard must support locked overlay.

---

## 4. Navigation Rules
- Tabs: max 4–5.
- Each tab maintains its own navigation stack.
- iOS uses large title nav when applicable.
- Android uses Material top app bar with elevation.
- Back navigation must follow platform conventions.
- Screen transitions must use platform-native motion.
- Deep links must support:
  - `scoova://school/{id}`
  - `scoova://review/{id}`
  - `scoova://subscribe`

---

## 5. Motion & Interaction Rules
- Button press: scale 1.0 → 0.95 → 1.0
- Card tap: subtle elevation increase
- Pull-to-refresh: native implementation only
- Reduce Motion: disable non-essential animations

Performance requirements:
- Animation must render at **minimum 60 FPS**.
- No janky transitions.

---

## 6. Accessibility Rules
- Minimum contrast:
  - Text 4.5:1 (normal), 3:1 (large/bold)
  - Icons/UI: 3:1
- All text supports dynamic scale.
- All interactive components ≥ 44×44.
- RTL support required (layout & icons auto-flipped).
- All images require semantic labels.

Localization requirements:
- No hardcoded strings.
- All text via `AppLocalizations`.
- Support pluralization & gendered language.
- Date/time formatting must use locale.

---

## 7. Dark Mode Rules
- Same tokens; theme switches via token mapping.
- No component uses fixed light/dark values.
- Elevation + shadows must respond to dark surfaces.

---

## 8. Testing Requirements

### 8.1 Golden Tests
- All component variants must have golden files.
- All screens must have golden snapshots.
- Failures block PR merge.

### 8.2 Accessibility Tests
- Use SemanticsTester + VoiceOver/TalkBack manual audit.

### 8.3 Device Matrix
Must test on:
- iPhone SE, iPhone 14 Pro Max, iPad
- Pixel 4, Pixel 6, Samsung S21

### 8.4 RTL & Dynamic Type
- 0.5x–2.0x scaling required.
- Arabic/Hebrew snapshots required.

---

## 9. Handoff Workflow (Figma → Tokens → Flutter)
1. Figma variables exported as JSON.
2. Convert via style-dictionary.
3. Generate Flutter theme (`app_theme.dart`).
4. Components consume tokens only.
5. Storybook documents all variants.
6. Lint rules enforce restrictions.

---

## 10. Lint Rules (Must Be Enforced)

### Block inline styles:
- BLOCK: `Color\(`
- BLOCK: `Color(0x`
- BLOCK: `EdgeInsets.all(` with numeric literal
- BLOCK: `TextStyle(` unless referencing tokens

### Require token imports:
- REQUIRE: `theme.spacing`
- REQUIRE: `theme.colors`
- REQUIRE: `theme.textTheme`

---

## 11. Versioning & Governance
- Use Semantic Versioning: **MAJOR.MINOR.PATCH**
- All token changes must be documented in CHANGELOG.
- Components cannot be modified without version bump.
- Deprecated tokens/components must remain for one major version.
- Design system governance owners:
  - **Design Lead**
  - **Frontend Architect**
  - **Product Owner**

---

## 12. Deliverables Checklist
- [ ] Tokens exported & mapped
- [ ] Components built with variants
- [ ] No inline styles (lint verified)
- [ ] Storybook examples ready
- [ ] Golden tests pass
- [ ] Accessibility audit complete
- [ ] RTL + dynamic type verified
- [ ] Cross-device tests passed
- [ ] Documentation updated

---

**Last updated:** Jan 2025

## AppConfig Integration Status
- AppConfig integration is complete, validated, and production-ready.
- The app dynamically loads brand colors from the API.
- Themes are applied reactively whenever configuration changes.
- Stripe is initialized using API-provided keys.
