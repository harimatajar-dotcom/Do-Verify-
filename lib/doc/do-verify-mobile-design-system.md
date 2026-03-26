# Do Verify — Mobile Design System v1.0

> **Purpose:** This document is the single source of truth for the Do Verify mobile app's design system. Use it when building Flutter screens, components, or any mobile UI for Do Verify. It covers design tokens, platform rules, components, gestures, and Flutter implementation specs.
>
> **Platforms:** iOS + Android · **Framework:** Flutter · **Accessibility:** WCAG AA · **Fonts:** Inter + JetBrains Mono

---

## Table of Contents

1. [Design Tokens — Colors](#1-design-tokens--colors)
2. [Semantic Color Tokens](#2-semantic-color-tokens)
3. [Dark Mode Overrides](#3-dark-mode-overrides)
4. [Typography Scale](#4-typography-scale)
5. [Spacing System](#5-spacing-system)
6. [Touch Targets](#6-touch-targets)
7. [Safe Areas](#7-safe-areas)
8. [Border Radius](#8-border-radius)
9. [Shadows](#9-shadows)
10. [Animation & Easing](#10-animation--easing)
11. [iOS vs Android Platform Rules](#11-ios-vs-android-platform-rules)
12. [Gesture Patterns](#12-gesture-patterns)
13. [Components](#13-components)
    - [Navigation Bars](#navigation-bars)
    - [Tab Bars](#tab-bars)
    - [Buttons & FAB](#buttons--fab)
    - [List Rows](#list-rows)
    - [Checklist Items](#checklist-items)
    - [Inputs & Search](#inputs--search)
    - [Segment Control](#segment-control)
    - [Bottom Sheets](#bottom-sheets)
    - [Badges & Tags](#badges--tags)
    - [Priority Indicators](#priority-indicators)
    - [Avatars](#avatars)
    - [Snackbars / Toasts](#snackbars--toasts)
    - [Notifications](#notifications)
    - [Progress Bars & Rings](#progress-bars--rings)
    - [Skeleton Loaders](#skeleton-loaders)
    - [Swipe Actions](#swipe-actions)
    - [Toggle Switches](#toggle-switches)
14. [Flutter Implementation](#14-flutter-implementation)
    - [DvColors](#dvcolors)
    - [DvSpacing](#dvspacing)
    - [DvText](#dvtext)
    - [DvRadius](#dvradius)
    - [ThemeData Setup](#themedata-setup)
    - [DvCheckRow Widget Example](#dvcheckrow-widget-example)

---

## 1. Design Tokens — Colors

### Primitive Palette

| Token               | Hex       | Usage                          |
|---------------------|-----------|--------------------------------|
| `emerald-50`        | `#ECFDF5` | Success bg, accent light       |
| `emerald-100`       | `#D1FAE5` | Accent muted                   |
| `emerald-200`       | `#A7F3D0` | —                              |
| `emerald-400`       | `#34D399` | Dark mode accent               |
| `emerald-500`       | `#10B981` | **Core accent / primary**      |
| `emerald-600`       | `#059669` | Accent hover, text accent      |
| `emerald-700`       | `#047857` | Success text                   |
| `emerald-900`       | `#064E3B` | Dark accent bg                 |
| `slate-0` (white)   | `#FFFFFF` | Surface base (light)           |
| `slate-50`          | `#F8FAFC` | Canvas background              |
| `slate-100`         | `#F1F5F9` | Sunken surface                 |
| `slate-200`         | `#E2E8F0` | Default border                 |
| `slate-300`         | `#CBD5E1` | Strong border, disabled text   |
| `slate-400`         | `#94A3B8` | Tertiary text                  |
| `slate-500`         | `#64748B` | —                              |
| `slate-600`         | `#475569` | Secondary text                 |
| `slate-700`         | `#334155` | —                              |
| `slate-800`         | `#1E293B` | —                              |
| `slate-900`         | `#0F172A` | Primary text, inverse surface  |
| `sky-50`            | `#F0F9FF` | Info bg                        |
| `sky-100`           | `#E0F2FE` | —                              |
| `sky-500`           | `#0EA5E9` | Info icon                      |
| `sky-700`           | `#0369A1` | Info text                      |
| `amber-50`          | `#FFFBEB` | Warning bg                     |
| `amber-500`         | `#F59E0B` | Warning icon                   |
| `amber-700`         | `#B45309` | Warning text                   |
| `rose-50`           | `#FFF1F2` | Danger bg                      |
| `rose-200`          | `#FECDD3` | —                              |
| `rose-500`          | `#F43F5E` | Danger icon                    |
| `rose-700`          | `#BE123C` | Danger text                    |
| `violet-100`        | `#EDE9FE` | —                              |
| `violet-500`        | `#8B5CF6` | —                              |
| `violet-600`        | `#7C3AED` | —                              |

---

## 2. Semantic Color Tokens

### Light Mode (default)

| Semantic Token            | Maps To        | Purpose                      |
|---------------------------|----------------|------------------------------|
| `core-accent`             | emerald-500    | Primary brand color          |
| `core-accent-hover`       | emerald-600    | Button hover                 |
| `core-accent-light`       | emerald-50     | Accent bg tint               |
| `core-accent-muted`       | emerald-100    | Tags, avatar bg              |
| `text-primary`            | slate-900      | Body text, titles            |
| `text-secondary`          | slate-600      | Descriptions, meta           |
| `text-tertiary`           | slate-400      | Timestamps, labels           |
| `text-disabled`           | slate-300      | Disabled text                |
| `text-inverse`            | white          | On dark surfaces             |
| `text-accent`             | emerald-600    | Links, active items          |
| `surface-canvas`          | slate-50       | Page background              |
| `surface-base`            | white          | Cards, sheets                |
| `surface-raised`          | white          | Elevated cards               |
| `surface-sunken`          | slate-100      | Inset areas, search bg       |
| `surface-accent`          | emerald-50     | Active nav item bg           |
| `surface-inverse`         | slate-900      | Snackbar bg                  |
| `border-default`          | slate-200      | Card borders, separators     |
| `border-strong`           | slate-300      | Checkbox border              |
| `border-focus`            | emerald-500    | Focus ring                   |

### Status Colors

| Status    | Background   | Text         | Icon         |
|-----------|-------------|--------------|--------------|
| Success   | emerald-50  | emerald-700  | emerald-500  |
| Info      | sky-50      | sky-700      | sky-500      |
| Warning   | amber-50    | amber-700    | amber-500    |
| Danger    | rose-50     | rose-700     | rose-500     |

---

## 3. Dark Mode Overrides

| Semantic Token            | Dark Value   |
|---------------------------|-------------|
| `text-primary`            | `#F1F5F9`   |
| `text-secondary`          | `#94A3B8`   |
| `text-tertiary`           | `#64748B`   |
| `text-inverse`            | `#0F172A`   |
| `text-accent`             | `#34D399`   |
| `surface-canvas`          | `#0A0F1A`   |
| `surface-base`            | `#111827`   |
| `surface-raised`          | `#1E293B`   |
| `surface-sunken`          | `#0F172A`   |
| `surface-accent`          | `#064E3B`   |
| `surface-inverse`         | `#F1F5F9`   |
| `border-default`          | `#1E293B`   |
| `border-strong`           | `#334155`   |
| `core-accent`             | `#10B981`   |
| `core-accent-hover`       | `#34D399`   |
| `core-accent-light`       | `#064E3B`   |
| `core-accent-muted`       | `#065F46`   |
| `status-success-bg`       | `#064E3B`   |
| `status-success-text`     | `#6EE7B7`   |
| `status-info-bg`          | `#0C4A6E`   |
| `status-info-text`        | `#BAE6FD`   |
| `status-warning-bg`       | `#78350F`   |
| `status-warning-text`     | `#FDE68A`   |
| `status-danger-bg`        | `#881337`   |
| `status-danger-text`      | `#FECDD3`   |

---

## 4. Typography Scale

Font family: **Inter** (all weights 300–800), monospace: **JetBrains Mono**

| Token             | Weight | Size  | Letter Spacing | Usage                       |
|-------------------|--------|-------|----------------|-----------------------------|
| `title-hero`      | 800    | 34px  | -0.03em        | Hero screen titles          |
| `title-1`         | 700    | 28px  | -0.02em        | Section headers             |
| `title-2`         | 700    | 24px  | -0.02em        | Subsection headers          |
| `title-3/nav`     | 700    | 16px  | 0em            | Navigation bar title        |
| `body-lg/list`    | 500    | 15px  | 0em            | List item titles            |
| `body`            | 400    | 14px  | 0em            | Default body text           |
| `caption/meta`    | 400    | 12px  | 0em            | Due dates, metadata         |
| `label/overline`  | 600    | 11px  | 0.06em (UC)    | Section headers, overlines  |
| `tab-label`       | 600    | 10px  | 0em            | Tab bar labels              |
| `mono/token`      | 400    | 12px  | 0em            | Code, IDs (JetBrains Mono)  |

**Rules:**
- Tighten letter-spacing at large sizes (24px+)
- Never go below 10px for any text
- Use uppercase + tracking for overline/label style

---

## 5. Spacing System

Base: **4pt grid** (finer than web for small screens). Page margins: **16pt** compact, **20pt** regular width.

| Token    | Value | Usage                                |
|----------|-------|--------------------------------------|
| `sp-1`   | 4px   | Icon gaps, badge padding             |
| `sp-2`   | 8px   | Inline gaps, chip padding            |
| `sp-3`   | 12px  | Row padding vertical, compact cells  |
| `sp-4` ★ | 16px  | Page margin, list row padding-x      |
| `sp-5`   | 20px  | Section gaps, card padding           |
| `sp-6`   | 24px  | Sheet header padding, modal padding  |
| `sp-8`   | 32px  | Section vertical spacing             |
| `sp-10`  | 40px  | Content area padding                 |
| `sp-12`  | 48px  | Top-of-screen breathing room         |
| `sp-16`  | 64px  | Large section breaks                 |

---

## 6. Touch Targets

> Every tappable element MUST meet minimum touch target sizes. Visual size can be smaller — use padding to extend the tap area.

| Token                | Size  | Platform | Usage                               |
|----------------------|-------|----------|-------------------------------------|
| `touch-min-ios`      | 44px  | iOS      | Nav bar buttons, tab icons, icon btns |
| `touch-min-android`  | 48px  | Android  | App bar icons, navigation items      |
| `touch-comfortable`  | 56px  | Both     | List rows, form fields, checkboxes   |
| `touch-large`        | 64px  | Both     | Primary CTA buttons, FABs           |

**Rules:**
- ❌ 32pt visual with no padding = too small, causes frustration
- ✅ 44pt minimum on iOS (Apple HIG)
- ✅ 48dp minimum on Android (Material Design)
- 👍 56pt for comfortable tap targets on both platforms
- 🎯 56pt+ for primary CTA / FAB — most important actions

---

## 7. Safe Areas

> Content must NEVER be clipped by notches, Dynamic Island, or home indicators.

### iPhone (Dynamic Island)

| Zone              | Height | Purpose               |
|-------------------|--------|-----------------------|
| Status bar + DI   | 59pt   | Top safe area         |
| Navigation bar    | 44pt   | Below status bar      |
| Content area      | flex   | Scrollable content    |
| Tab bar           | 49pt   | Above home indicator  |
| Home indicator    | 34pt   | Bottom safe area      |

### Android

| Zone              | Height | Purpose               |
|-------------------|--------|-----------------------|
| Status bar        | 24dp   | Top safe area         |
| Navigation bar    | 48dp   | Bottom nav buttons    |

### Rules

**✅ DO:**
- Wrap all screens with `SafeArea` widget
- Pad fixed bottom bars with home indicator height
- Use `MediaQuery.of(context).padding` for dynamic values

**❌ DON'T:**
- Never hardcode safe area values
- Don't place interactive content under the Dynamic Island
- Never ignore bottom safe area on FABs

---

## 8. Border Radius

| Token        | Value  | Usage                             |
|--------------|--------|-----------------------------------|
| `radius-sm`  | 4px    | Small elements, priority dots     |
| `radius-md`  | 8px    | List row icons, small cards       |
| `radius-lg`  | 12px   | Code blocks, gesture icons        |
| `radius-xl`  | 16px   | Cards, buttons, list sections     |
| `radius-2xl` | 20px   | Bottom sheets (top corners)       |
| `radius-full`| 9999px | Pills, avatars, toggles, FABs    |

---

## 9. Shadows

| Token        | Value                              | Usage                 |
|--------------|------------------------------------|-----------------------|
| `shadow-xs`  | `0 1px 2px rgb(0 0 0 / 0.06)`     | Cards, tables         |
| `shadow-sm`  | `0 2px 8px rgb(0 0 0 / 0.08)`     | Toggle knob           |
| `shadow-md`  | `0 4px 16px rgb(0 0 0 / 0.10)`    | Card hover            |
| `shadow-lg`  | `0 8px 32px rgb(0 0 0 / 0.12)`    | FAB, snackbar         |
| `shadow-sheet`| `0 -4px 24px rgb(0 0 0 / 0.10)`  | Bottom sheet          |

Dark mode `shadow-sheet`: `0 -4px 24px rgb(0 0 0 / 0.4)`

---

## 10. Animation & Easing

| Token           | Value                             | Usage              |
|-----------------|-----------------------------------|--------------------|
| `duration-fast` | 150ms                             | Toggles, micro     |
| `duration-base` | 250ms                             | Standard transitions |
| `duration-slow` | 350ms                             | Sheet open, progress |
| `easing-out`    | `cubic-bezier(0, 0, 0.2, 1)`     | Most transitions   |
| `easing-spring` | `cubic-bezier(0.34, 1.56, 0.64, 1)` | Toggle bounce   |
| `easing-in-out` | `cubic-bezier(0.4, 0, 0.2, 1)`   | Sheet slide        |

---

## 11. iOS vs Android Platform Rules

| Attribute          | iOS (Apple HIG)                              | Android (Material 3)                     |
|--------------------|----------------------------------------------|------------------------------------------|
| Min touch target   | 44pt × 44pt                                  | 48dp × 48dp                              |
| Navigation         | Navigation Bar (top) + Tab Bar (bottom)      | Top App Bar + Navigation Bar (bottom)    |
| Back gesture       | Swipe from left edge                         | Back button / gesture from sides         |
| Status bar height  | Dynamic Island: 59pt · Notch: 44pt · None: 20pt | 24dp standard                         |
| Home indicator     | 34pt safe area at bottom                     | ~20dp gesture nav bar                    |
| Font rendering     | SF Pro (system) / Inter override             | Roboto (system) / Inter override         |
| Primary action     | Top-right nav bar button                     | FAB (bottom-right)                       |
| Modals             | Sheet (half/full) with card drag             | Bottom Sheet + Modal                     |
| Haptics            | UIFeedbackGenerator (light/medium/heavy)     | VibrationEffect (CLICK, HEAVY_CLICK)     |
| Transitions        | Slide right-to-left (push), present bottom   | Fade + scale, shared element transitions |

---

## 12. Gesture Patterns

> Never override system gestures. Swipe actions must have a visual affordance — don't hide them completely.

| Gesture               | Action                    | Visual                                  | Haptic          |
|------------------------|---------------------------|-----------------------------------------|-----------------|
| Swipe Right →          | Mark as complete          | Green bg + checkmark icon               | Medium impact   |
| Swipe Left ←           | Delete (requires confirm) | Red bg + trash icon                     | Heavy           |
| Pull Down ↓            | Refresh / sync tasks      | Custom spinner (brand emerald)          | Light at threshold |
| Long Press             | Context menu              | Edit, Duplicate, Move, Priority, Delete | Medium on trigger |
| Pinch                  | Not used                  | —                                       | —               |
| Drag & Drop            | Reorder within list       | Item elevates with shadow               | Light           |

---

## 13. Components

### Navigation Bars

- **Height:** 44pt (iOS nav bar standard)
- **Title:** Centered, 16px/700 weight
- **Back button:** Left-aligned, emerald accent color, "< Back" text + icon
- **Actions:** Right-aligned, 32px circular icon buttons
- **Action button (accent):** Emerald background, white icon
- **Background:** `surface-base` with 1px `border-default` bottom border

### Tab Bars

- **Height:** 83pt (49pt tab bar + 34pt home indicator safe area)
- **Items:** Icon (22px) + label (10px/600 weight)
- **Active state:** Emerald accent for icon stroke and label
- **Inactive state:** `text-tertiary` color
- **Badge:** Red circle (16px), 9px/700 white text, 1.5px white border, positioned top-right of icon
- **Background:** `surface-base` with 1px `border-default` top border
- **Padding top:** 8px

**Tabs for Do Verify:** Today, My Tasks, Team, Notifications, Settings

### Buttons & FAB

**Button variants:**

| Variant     | Background             | Text Color        | Active State                  |
|-------------|------------------------|-------------------|-------------------------------|
| Primary     | `core-accent`          | white             | `core-accent-hover` + scale(0.98) |
| Secondary   | `surface-sunken`       | `text-primary`    | opacity 0.7 + scale(0.98)    |
| Ghost       | transparent            | `core-accent`     | `surface-accent` bg           |
| Danger      | `status-danger-bg`     | `status-danger-text` | —                          |

**Button sizes:**

| Size | Height | Padding H | Font Size | Border Radius |
|------|--------|-----------|-----------|---------------|
| sm   | 36px   | 16px      | 14px      | `radius-lg`   |
| md   | 44px   | 20px      | 15px      | `radius-xl`   |
| lg   | 52px   | 24px      | 16px      | `radius-xl`   |

**Full-width CTA:**
- Height: 54px, width: 100%, font: 16px/700
- Background: `core-accent`, color: white
- Border radius: `radius-xl`
- Box shadow: `0 4px 16px rgba(16, 185, 129, 0.3)`

**Icon Button:**
- Size: 44×44px, border-radius: full
- Background: `surface-sunken`
- Icon: 18px, `text-primary` stroke

**FAB (Floating Action Button):**
- Size: 56×56px, border-radius: full
- Background: `core-accent`, icon: 22px white
- Shadow: `0 4px 16px rgba(16, 185, 129, 0.4)`
- Position: bottom-right, above tab bar

**Extended FAB:**
- Height: 52px, border-radius: full
- Background: `core-accent`, white text/icon
- Label: 15px/600 weight
- Icon: 18px + text label

### List Rows

- **Grouped in sections** with rounded corners (`radius-xl`)
- **Background:** `surface-base`
- **Section header:** 11px/600, uppercase, `text-tertiary`, 0.06em letter-spacing
- **Row min height:** 44pt (iOS), comfortable: 56pt
- **Row padding:** 12px vertical, 16px horizontal
- **Separator:** 1px `border-default` (last row: no border)
- **Icon:** 30×30px, `radius-md`, centered SVG icon (16px, white stroke)
- **Title:** 15px/500, `text-primary`
- **Subtitle:** 12px, `text-tertiary`
- **Right side:** Value text + chevron icon (16px, `text-tertiary`)
- **Toggle rows:** Replace chevron with toggle switch

### Checklist Items

> **The hero component of Do Verify.**

- **Checkbox:** 22×22px circle, 2px `border-strong` border
- **Checked state:** Filled `core-accent`, white checkmark SVG (12px)
- **Row min height:** 56pt (comfortable touch target)
- **Row padding:** 12px vertical, 16px horizontal
- **Gap:** 12px between checkbox and content
- **Title:** 15px/400, `text-primary`
- **Completed title:** Strikethrough, `text-tertiary` color
- **Meta row:** Below title, flex wrap, 3px top margin
  - Priority indicator
  - Badge (category/status)
  - Due date text (11px, `text-tertiary`)
  - Assignee avatar (24px)
- **Overdue:** Left border 3px `rose-500`
- **High priority:** Left border 3px `amber-500`

### Inputs & Search

**Standard Input:**
- Height: 48px
- Padding: 0 16px
- Background: `surface-base`
- Border: 1.5px `border-default`
- Border radius: `radius-xl` (16px)
- Font: 15px, `text-primary`
- Placeholder: `text-tertiary`
- Focus: border changes to `border-focus` (emerald-500)

**Search Bar:**
- Height: 40px
- Background: `surface-sunken` (no border)
- Border radius: `radius-lg` (12px)
- Left icon: Search magnifier (16px, `text-tertiary`)
- Padding left: 36px (for icon)
- Font: 14px
- Placeholder: "Search tasks…"

**Label:**
- 13px/600, `text-primary`
- Spacing below label: `sp-1` (4px)

### Segment Control

- Background: `surface-sunken`
- Border radius: `radius-xl`
- Padding: 3px, gap: 2px
- Item height: 32px
- Item border radius: `radius-lg`
- Inactive: 13px/500, `text-secondary`
- Active: `surface-base` bg, `text-primary`, 600 weight, `shadow-xs`

### Bottom Sheets

**Structure:**
- Top corners: `radius-2xl` (20px)
- Background: `surface-base`
- Shadow: `shadow-sheet`
- Border top: 1px `border-default`

**Drag handle:**
- Width: 36px, height: 5px
- Color: `border-strong`
- Border radius: full
- Margin: 12px auto

**Sheet header:**
- Padding: 8px 16px 16px
- Title: 16px/700
- Close button on right
- Border bottom: 1px `border-default`

**Types:**
1. **Action Sheet** — List of actions with icons (edit, duplicate, move, delete)
2. **Form Sheet** — Input fields + CTA button at bottom
3. **Backdrop tap:** Always dismisses the sheet

### Badges & Tags

- Border radius: full
- Font: 11px/600
- Padding: 2px 8px
- Dot indicator: 5px circle, `currentColor`
- Max 2 words per badge on mobile

| Variant  | Background            | Text Color            |
|----------|-----------------------|-----------------------|
| Success  | `status-success-bg`   | `status-success-text` |
| Info     | `status-info-bg`      | `status-info-text`    |
| Warning  | `status-warning-bg`   | `status-warning-text` |
| Danger   | `status-danger-bg`    | `status-danger-text`  |
| Neutral  | `surface-sunken`      | `text-secondary`      |
| Accent   | `core-accent-muted`   | `text-accent`         |

### Priority Indicators

- Font: 11px/600
- Dot: 7×7px, `radius-sm` (2px)

| Level   | Text Color            | Dot Color    |
|---------|-----------------------|-------------|
| Urgent  | `status-danger-text`  | rose-500    |
| High    | `status-warning-text` | amber-500   |
| Medium  | `status-info-text`    | sky-500     |
| Low     | `text-tertiary`       | slate-300   |

### Avatars

- Shape: Circle
- Font: 700 weight, Inter
- Background: `core-accent-muted`
- Text: `text-accent`

| Size | Dimensions | Font Size |
|------|-----------|-----------|
| xs   | 24×24px   | 10px      |
| sm   | 32×32px   | 12px      |
| md   | 40×40px   | 14px      |
| lg   | 48×48px   | 16px      |

### Snackbars / Toasts

- Position: Bottom of screen, above tab bar
- Background: `slate-800`
- Text: white, 14px/500
- Border radius: `radius-xl`
- Shadow: `shadow-lg`
- Padding: 12px 16px
- Horizontal margin: 16px
- Icon: 16px (left)
- Action text: Right-aligned, emerald-400, 13px/700
- Auto-dismiss: 4 seconds
- Max one line of text
- Include "Undo" action for reversible operations

**Error variant:**
- Background: `status-danger-bg`
- Text: `status-danger-text`
- Action: "Retry" instead of "Undo"

### Notifications

- **Unread:** Left border 3px `core-accent` + subtle emerald tint bg (`rgba(16,185,129,0.04)`)
- **Unread dot:** 8px circle, `core-accent`, top-right
- **Avatar/icon:** 32-36px
- **Title:** 13px/500, `text-primary` (with bold `<strong>` for task names)
- **Meta:** 11px, `text-tertiary`, 2px top margin
- **Row padding:** 12px 16px
- **Separator:** 1px `border-default`

### Progress Bars & Rings

**Linear Progress:**
- Track: `surface-sunken` bg, full border-radius
- Sizes: 4px (sm) or 8px (md) height
- Fill variants:
  - Default: `core-accent`
  - Gradient: `emerald-400` → `emerald-600`
  - Warning: `amber-500`
  - Danger: `rose-500`
- Label above: 13px/600 title + 12px mono value

**Circular Progress:**
- SVG-based, 48×48px viewport
- Track: `surface-sunken` stroke (5px width)
- Fill: `core-accent` stroke (5px), round linecap
- Center text: 11px/700
- Below text: "x / y" in xs tertiary

| Percentage | Fill Color     | Note                  |
|------------|----------------|-----------------------|
| 0%         | core-accent    | Empty ring            |
| 1-49%      | amber-500      | Partial / warning     |
| 50-99%     | core-accent    | Good progress         |
| 100%       | core-accent    | "Done!" center text   |

### Skeleton Loaders

> Always show skeletons on initial load — never a spinner for list content. Match exact layout of loaded content.

- Background: Shimmer gradient animation (1.5s infinite linear)
- Gradient: `surface-sunken` → `surface-base` → `surface-sunken`
- Border radius: `radius-md`
- **Checklist skeleton:** 22px circle + 70% width bar + 40% width bar
- **Progress skeleton:** Full width title + value bars + 8px track bar

### Swipe Actions

**Left swipe (Delete):**
- Background: `rose-500`
- Icon: Trash (18px, white)
- Label: "Delete" (10px/600, white)
- Width: 80px
- Requires confirmation for destructive items

**Right swipe (Complete):**
- Background: `core-accent`
- Icon: Checkmark (18px, white)
- Label: "Done" (10px/600, white)
- Width: 80px

### Toggle Switches

- Width: 51px, height: 31px
- Border radius: full
- Off state: `border-strong` background
- On state: `core-accent` background
- Knob: 27×27px white circle, 2px inset
- Animation: `duration-base` with `easing-spring`
- Knob shadow: `shadow-sm`

---

## 14. Flutter Implementation

### DvColors

```dart
// lib/theme/dv_colors.dart
import 'package:flutter/material.dart';

class DvColors {
  // Primitive
  static const emerald50  = Color(0xFFECFDF5);
  static const emerald100 = Color(0xFFD1FAE5);
  static const emerald500 = Color(0xFF10B981);
  static const emerald600 = Color(0xFF059669);
  static const emerald700 = Color(0xFF047857);
  static const slate50    = Color(0xFFF8FAFC);
  static const slate100   = Color(0xFFF1F5F9);
  static const slate200   = Color(0xFFE2E8F0);
  static const slate400   = Color(0xFF94A3B8);
  static const slate600   = Color(0xFF475569);
  static const slate900   = Color(0xFF0F172A);
  static const rose500    = Color(0xFFF43F5E);
  static const amber500   = Color(0xFFF59E0B);

  // Semantic — Light
  static const textPrimary   = slate900;
  static const textSecondary = slate600;
  static const textAccent    = emerald600;
  static const surfaceBase   = Color(0xFFFFFFFF);
  static const surfaceCanvas = slate50;
  static const borderDefault = slate200;
  static const coreAccent    = emerald500;

  // Semantic — Dark
  static const darkTextPrimary   = Color(0xFFF1F5F9);
  static const darkSurfaceBase   = Color(0xFF111827);
  static const darkSurfaceCanvas = Color(0xFF0A0F1A);
  static const darkBorderDefault = Color(0xFF1E293B);
}
```

### DvSpacing

```dart
// lib/theme/dv_spacing.dart
class DvSpacing {
  static const double sp1  = 4.0;
  static const double sp2  = 8.0;
  static const double sp3  = 12.0;
  static const double sp4  = 16.0;  // ← page margin
  static const double sp5  = 20.0;
  static const double sp6  = 24.0;
  static const double sp8  = 32.0;
  static const double sp12 = 48.0;
}
```

### DvText

```dart
// lib/theme/dv_text.dart
class DvText {
  static const _base = TextStyle(
    fontFamily: 'Inter',
    color: DvColors.textPrimary,
  );

  static final titleHero = _base.copyWith(
    fontSize: 34, fontWeight: FontWeight.w800,
    letterSpacing: -0.03,
  );
  static final title1 = _base.copyWith(
    fontSize: 28, fontWeight: FontWeight.w700,
    letterSpacing: -0.02,
  );
  static final navTitle = _base.copyWith(
    fontSize: 16, fontWeight: FontWeight.w700,
  );
  static final listTitle = _base.copyWith(
    fontSize: 15, fontWeight: FontWeight.w500,
  );
  static final body = _base.copyWith(fontSize: 14);
  static final caption = _base.copyWith(
    fontSize: 12,
    color: DvColors.textSecondary,
  );
  static final label = _base.copyWith(
    fontSize: 11, fontWeight: FontWeight.w600,
    letterSpacing: 0.06,
  );
  static final tabLabel = _base.copyWith(
    fontSize: 10, fontWeight: FontWeight.w600,
  );
}
```

### DvRadius

```dart
// lib/theme/dv_radius.dart
class DvRadius {
  static const sm   = BorderRadius.circular(4);
  static const md   = BorderRadius.circular(8);
  static const lg   = BorderRadius.circular(12);
  static const xl   = BorderRadius.circular(16);
  static const xl2  = BorderRadius.circular(20);
  static const full = BorderRadius.circular(999);
}
```

### ThemeData Setup

```dart
// lib/theme/dv_theme.dart
ThemeData get lightTheme => ThemeData(
  useMaterial3: true,
  fontFamily: 'Inter',
  colorScheme: ColorScheme.light(
    primary:    DvColors.coreAccent,
    background: DvColors.surfaceCanvas,
    surface:    DvColors.surfaceBase,
    onPrimary:  Colors.white,
    onSurface:  DvColors.textPrimary,
    outline:    DvColors.borderDefault,
    error:      DvColors.rose500,
  ),
  appBarTheme: AppBarTheme(
    backgroundColor: DvColors.surfaceBase,
    foregroundColor: DvColors.textPrimary,
    elevation: 0,
    titleTextStyle: DvText.navTitle,
    toolbarHeight: 44,
  ),
  checkboxTheme: CheckboxThemeData(
    shape: CircleBorder(),
    fillColor: MaterialStateProperty.resolveWith((s) =>
      s.contains(MaterialState.selected)
        ? DvColors.coreAccent : Colors.transparent,
    ),
  ),
);
```

### DvCheckRow Widget Example

```dart
class DvCheckRow extends StatelessWidget {
  final String title;
  final bool isChecked;
  final DvPriority priority;
  final VoidCallback onTap;

  const DvCheckRow({
    required this.title,
    required this.isChecked,
    this.priority = DvPriority.medium,
    required this.onTap,
  });

  Widget build(BuildContext ctx) {
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: BoxConstraints(minHeight: 56),
        padding: EdgeInsets.symmetric(
          horizontal: DvSpacing.sp4,
          vertical: DvSpacing.sp3,
        ),
        decoration: priority.borderDecoration,
        child: Row(
          children: [
            DvCircleCheckbox(checked: isChecked),
            SizedBox(width: DvSpacing.sp3),
            Expanded(child: DvTaskContent(
              title: title, done: isChecked,
            )),
          ],
        ),
      ),
    );
  }
}
```

### SafeArea Pattern

```dart
// Always wrap screens with SafeArea
Widget build(BuildContext context) {
  return SafeArea(
    child: Scaffold(
      body: YourContent(),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).padding.bottom,
        ),
        child: DvTabBar(),
      ),
    ),
  );
}
```

---

## Quick Reference: Key App Screens

1. **Today Screen** — Hero title "My Tasks", progress summary (circular ring + stats), segmented control (All/Active/Done), checklist items grouped by section, FAB bottom-right
2. **Task Detail Screen** — Back nav bar, large task title with checkbox, meta info (due date, assigned, list), subtasks list, "Mark as Complete" CTA
3. **Navigation:** 5-tab bar (Today, My Tasks, Team, Notifications, Settings)

---

*Do Verify Mobile Design System v1.0.0 · iOS + Android · Flutter ready · Feb 2026*
*Apple HIG · Material Design 3 · WCAG AA · Inter + JetBrains Mono*
