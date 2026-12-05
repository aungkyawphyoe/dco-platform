# AutoX design system

Mobile, Admin, Fleet, and the marketing site use ASCII Garage. The shared light and dark sources define colors, motion, and platform corner sizes. See [theme sources](theme/README.md).

**Modes:** dark and light (default follows the system).  
**ASCII Garage:** amber `#FFA31A` on black in dark mode. Light mode uses deep amber `#965100` accents on warm white with white cards.

**Fixed-color exemptions (intentional, not drift):** QR codes stay dark modules on white in both modes (they do not scan otherwise); brand logo plates keep their white background in both modes.

---

## Component rules

### Mobile cards — required for all new and redesigned features

Cards use **elevation and soft shadows, with no permanent border**. Use Flutter `DcoCard` (`mobile/lib/core/widgets/dco_card.dart`) for the shared `background.card` surface, `radius.lg` corners, and `shadows.card`; use `shadows.elevated` for a featured plan or other primary card. Default Flutter `Card` also has elevation and no outline. Selected cards use a filled surface and an explicit selection icon, not a border. Keep shadows outside clipping parents and leave enough spacing to see their depth in both themes.

This applies to future mobile feature implementations and to cards being redesigned. Borders on input controls, separators between rows, and keyboard-focus indicators are not card outlines and remain available for accessibility.

### Surfaces

- Use `input` for fields, `nav` for navigation, `overlay` for modal scrims, and `skeleton` for loading blocks.

### Text

- `caption` — muted copy that still reads on cards
- Use `onAccent` for black text on amber fills.
- `disabled`, `link`

### Buttons

Hover / pressed / disabled for primary, secondary, tertiary.  
**Destructive** is outline rust (`#E07A6C`), not a red fill — keeps the garage quiet.

Mobile buttons use the kit's small round shape and a 48 dp minimum height, shared with single-line fields. Use `DcoButton` for actions that need a loading state. The Flutter button themes apply the same design to native filled, outlined, and text actions.

### Mobile chips, dialogs, and navigation

- Use `DcoFilterChip` to filter lists and `ChoiceChip` for a single selection among chips. Selected filters show a checkmark. The shared theme gives all chips an 8 dp corner radius.
- Use `AlertDialog`, `showDatePicker`, and `showTimePicker` for decisions and date or time entry. The app theme supplies the surface and 28 dp shape. Use the native picker behavior and locale formatting.
- Use AutoX’s `CustomFloatingNavBar` for the shared app shell. The floating shape and expanding label are intentional parts of the mobile design.

See the [Material 3 Design Kit component index](https://www.figma.com/design/YMO5YwvU8O9J65pCDgVxYP/Material-3-Design-Kit--Community-?node-id=55879-3580).

### Status and product feedback

| Token | Hex | Use |
|-------|-----|-----|
| success / healthy | `#7CB89A` | Plan item OK, sync up to date |
| warning / due soon | `#E39A3C` | Due soon (not brand gold) |
| danger / overdue | `#E07A6C` | Overdue, form error, deactivate |
| info / queuedSync | `#7AA0B8` | Offline queued, informational |

### Input

Background, default border, focus = gold, error = danger, placeholder = tertiary.

On mobile, use Material 3 outlined fields with floating labels, 4 dp corners, and a 48 dp minimum height. Let multiline fields and supporting text grow as needed. Use `DcoTextField` for controller-based entry. Use Flutter `TextFormField` for form validation and `DropdownButtonFormField` for selections. All three inherit the outline, padding, and interaction states from `buildDcoTheme`. Put examples in `hintText`, instructions in `helperText`, and validation in `errorText` or the form validator. Use the same label pattern in auth, Personal, and Driver forms.

Use the [Material 3 Design Kit](https://www.figma.com/design/YMO5YwvU8O9J65pCDgVxYP/Material-3-Design-Kit--Community-?node-id=55141-14259) as the reference for mobile component variants and states. Apply AutoX’s tokens for light and dark themes.

### Expense chart hues

Separate from brand gold so a fuel *expense* slice does not look like a selected nav item.

### Radius, space, type, motion

- 4px grid (`space.1` … `space.7`)
- Cards `radius.md` 8; pills `radius.full`
- **Barlow** for titles (condensed workshop signage)
- **IBM Plex Sans** for body (spec-sheet, readable)
- **IBM Plex Mono** for VIN, plates, amounts
- Motion 120–180ms; honor reduced-motion

Load on mobile via `google_fonts`. Load on web via Google Fonts or self-host the same families. Do not substitute Inter / Roboto without updating this file.

---

## How to use gold

Allowed: primary button, active icon, focus ring, selected vehicle chip, text links.

Not allowed: screen backgrounds, overdue badges, chart-only decoration, large hero blocks.

---

## Platform mapping

After editing a theme JSON file, run `node tools/generate-theme.mjs` from the repo root. The generator checks that the dark and light keys match. `mobile/build.yaml` excludes the Node-generated Flutter theme from Dart `build_runner`. Run `dart run build_runner build` from `mobile/` to generate other Dart models.

### Flutter

`buildDcoTheme(Brightness)` picks `DcoTokens.asciiGarageDark` or `DcoTokens.asciiGarageLight`. The app applies the mode selected in Settings → Appearance. A device-wide copy (`entry.theme`) supplies the preference for the introduction and auth screens when signed out.

Dark mode uses a black page, charcoal cards, and amber `#FFA31A` accents. Light mode uses a warm white page `#F7F7F5`, white cards, and deep amber `#965100` for accent text, icons, and focus rings. Both modes use black text on amber primary buttons.

`ThemeData`:

- `scaffoldBackgroundColor` → background.primary
- `cardColor` → background.card
- `colorScheme.primary` → text.accent
- `colorScheme.onPrimary` → text.onAccent
- `colorScheme.error` → status.danger.fg
- `navigationBarTheme` icons → icon.active / icon.inactive

No Material 3 default purple. Seed from these files only.

### Web (admin + fleet)

Generated `theme-tokens.css` defines ASCII Garage colors under `:root, html.light` for light mode and `html.dark` for dark mode. The `dco_theme` cookie carries the user's Light, Dark, or System choice. The server renders the class, and an inline script resolves System via `prefers-color-scheme` before the first paint.

```css
html.light {
  --bg-primary: #f7f7f5;
  --bg-card: #ffffff;
  --text-primary: #000000;
  --accent: #965100;
  --btn-primary-bg: #ffa31a;
  --radius-md: 8px;
}
```

The shell is the same in both modes. Tables sit on `background.card`; sticky header on `background.secondary`.

### Portal light mode

- Use `#FFA31A` with black labels for filled primary controls.
- Use `#965100` for accent text, links, focus rings, and active icons.
- Use the status and chart tokens for feedback and data.

---

## Accessibility

- Body and titles: primary or secondary text only
- Helper text on cards: caption, not tertiary
- Focus visible: `border.focus` 2px, never remove outlines
- Do not convey overdue by color alone — keep the word “Overdue” / icon
- Hit targets 44×44 on mobile; 32px min on admin tables with padding

---

## Source of truth

1. This document for rules  
2. [Theme sources](theme/README.md) for values

If a screen needs a new color, add it here first. Do not one-off hex in widgets.

### Marketing website

The public AutoX site uses the generated ASCII Garage palette and site-specific styles. Plex Sans carries headings and text. Square panels and shared vertical rails frame real product captures. The highway on the homepage uses square-cell animation, and supporting garage illustrations use static characters. The footer and closing invitations use a full amber ground with black ink. These choices apply to the marketing and legal routes in `site/`.
