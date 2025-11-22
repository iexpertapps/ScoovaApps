# Scoova Design System (v2.5) — Mobile Edition (.mdc)

## Metadata
- **version:** 2.5  
- **platform:** Flutter (iOS & Android)  
- **owner:** Scoova DesignOps + Mobile Engineering  
- **alignment:** Airbnb Soft Design Language + Linear Motion + Material 3 Human Interface Patterns  
- **updated:** 2025-11-22  
- **fallback_file:** Scoova_Design_System_Flutter_v2_5.md  
- **app_config_api:** [AppConfig API](https://scoovapro-production.up.railway.app/api/v1/app-config/)

## Objective
**description:**  
Scoova Design System v2.5 defines a premium, emotion-first mobile experience.  
Core principles: Aesthetic Harmony, Fluid Motion, Delightful Interactions.  
Maintains consistency across iOS and Android.

## Tokens

### Colors
- **accentCoral500:** #FF385C / #FF647A  
- **accentCoral400:** #FF5A76 / #FF7B8E  
- **surfacePrimary:** #FFFFFF / #111111  
- **textPrimary:** #111111 / #FAFAFA  
- **success:** #00A884 / #4ADEB8  

### Typography
- **DisplayXL:** 700 / 32-48 / Hero  
- **TitleL:** 600 / 22-28 / Headers  
- **BodyM:** 400 / 14-16 / Paragraph  
- **Caption:** 500 / 12-13 / Labels  

### Spacing
- **space_0:** 0  
- **space_2:** 2  
- **space_4:** 4  
- **space_8:** 8  
- **space_12:** 12  
- **space_16:** 16  
- **space_20:** 20  
- **space_24:** 24  
- **space_32:** 32  
- **space_40:** 40  
- **space_48:** 48  

### Corner Radius
- **radius_0:** 0  
- **radius_4:** 4  
- **radius_8:** 8  
- **radius_12:** 12  
- **radius_16:** 16  
- **radius_24:** 24  

### Motion
- **motionDefault:** 250ms / easeOutCubic  
- **motionSpring:** 400ms / elasticOut  

## Component Architecture
- **rule:** Atoms → Molecules → Organisms → Templates → Screens  
- **enforce:** true  

## Rules

### Color Usage
- **description:** All color usage must reference tokens defined in Tokens.Colors or ThemeExtensions.  
- **enforce:** true  
- **fallback:** Scoova_Design_System_Flutter_v2_5.md  

### Typography Usage
- **description:** All text styling must use responsive Flutter typography tokens (TextTheme/GoogleFonts mapping).  
- **enforce:** true  

### Spacing Usage
- **description:** No arbitrary padding/margin. Use tokens.Spacing.* values via constants or ThemeExtensions.  
- **enforce:** true  

### Corner Radius Usage
- **description:** All radii must reference tokens.CornerRadius.*; avoid inline values.  
- **enforce:** true  

### Motion Usage
- **description:** Animations must use motion tokens; prefer implicit animations for small UI changes.  
- **enforce:** true  

### Data Visualization
- **description:** Charts must use fl_chart with animation, tooltip, and empty state handling.  
- **validate:** true  

### Navigation
- **description:** Navigation must support sticky headers, scroll memory; transitions ≤350ms.  
- **validate:** true  

### Modal Guidelines
- **description:** Modals must use blur overlay, radius token, fade+slideUp animation, and support full-screen sheets.  
- **enforce:** true  

### Accessibility
- **description:** WCAG AA support, Semantics(), VoiceOver/TalkBack labels, and reduced-motion preference handling mandatory.  
- **enforce:** true  

### Inline Styling
- **description:** Inline styles not allowed. Replace EdgeInsets/TextStyle/BoxDecoration with token-backed helpers.  
- **action:** error  

## WOW Framework
- **visual_harmony:** 8.8  
- **motion_delight:** 8.8  
- **emotional_tone:** 8.8  
- **consistency:** 8.8  
- **audit_agent:** WOW_AUDIT_AGENT  
- **validate:** true  

## Tools
- **list:** FigmaTokens, Dashbook, Bloc, Riverpod, Analyzer, GoldenTest, CI: Run token lint + golden tests on each PR  

## Rollout Phases
1. Tokens + Core Widgets  
2. Motion + Navigation  
3. Accessibility + Language Support  
4. Dashboard + Data Viz  
5. Release + Monitoring  

## AppConfig Integration
- **description:**  
AppConfig API must provide dynamic brand colors and themes.  
The app must attempt to load dynamic tokens at boot and fallback to DS v2.5 tokens when unavailable.  
Implement network-safe caching and version compatibility checks.  
- **validate:** true  
- **pattern:** AppConfig|Theme.of(context)  

## Implementation Notes
- **prefer_theme_extension:** true  
- **token_naming_convention:** snake_case lower  
- **localization:** All token labels must support i18n where applicable  
- **migration_guidance:**  
  - Add a token-mapping layer when upgrading from v2.x → v2.5  
  - Create automated linter rules to detect inline values  

## Changelog
- **2025-11-22:** Added spacing scale and corner radius tokens; produced .mdc formalization for ingestion.  
