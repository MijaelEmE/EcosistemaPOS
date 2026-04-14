# Technical Design: pos-total-redesign-minimalist

## 1. Design System Foundation

### 1.1 Colors (`lib/ui/core/colors.dart`)
- `AppColors.background`: `#FFFFFF`
- `AppColors.surface`: `#F5F5F7`
- `AppColors.textPrimary`: `#1D1D1F`
- `AppColors.textSecondary`: `#86868B`
- `AppColors.accent`: `#000000`
- `AppColors.success`: `#24D164`

### 1.2 Typography (`lib/ui/core/typography.dart`)
Using `GoogleFonts.inter()`:
- `Display`: 32px, Bold, -0.5px spacing.
- `Header`: 20px, Semi-bold.
- `Body`: 16px, Regular, 1.5 height.
- `Muted`: 14px, Medium, Secondary color.

### 1.3 Theme (`lib/ui/core/theme.dart`)
- **Borders**: 1px solid using `AppColors.textSecondary` with low opacity or `AppColors.surface` for subtle separation.
- **Radius**: 12px for all containers and buttons.
- **Shadows**: None (elevation 0).
- **Buttons**: Flat, high contrast (Accent background for primary actions).

## 2. Legacy Migration
- Move `lib/ui/` -> `lib/ui_legacy/`.
- Temporary `main.dart` fix to point to a placeholder `Home` or update imports if simple.
