# Flat Neutral Style Guide

A dense, flat, bordered UI aesthetic: neutral grayscale surfaces, hard corners,
borders instead of shadows, and color used only as signal. Tailwind v4 classes
below; the same values apply to any CSS.

Apply this when asked for "the flat style", "the job-alerts style", "squared /
neutral look", or when extending a project already built this way.

## Base Stylesheet

Every project gets this once in its global CSS. Each line closes a gap that
per-element classes kept missing.

```css
@custom-variant dark (&:where(.dark, .dark *));

@layer base {
  *, ::before, ::after {
    border-color: var(--color-neutral-800);
    border-radius: 0 !important;
  }
  * { scrollbar-width: thin; scrollbar-color: var(--color-neutral-700) transparent; }
  html {
    color-scheme: dark;
    accent-color: var(--color-neutral-100);
    scrollbar-gutter: stable;
  }
  button:not(:disabled), [role="button"]:not([aria-disabled="true"]), label[for] {
    cursor: pointer;
  }
}
::-webkit-slider-thumb { border-radius: 0 !important; }
::-moz-range-thumb { border-radius: 0 !important; }
```

Why each line exists:
- `@custom-variant dark`: Tailwind v4 `dark:` follows the OS media query by
  default, so a `.dark` class toggle silently does nothing without it.
- `border-color`: Tailwind v4 `border` / `divide-*` default to `currentColor`, so
  any border missing a color class renders as a bright text-colored line.
- `border-radius` on `::before` / `::after` and the thumb rules: `*` never
  matches pseudo-elements, so slider thumbs and decorative pseudo-elements stay
  round otherwise. The two thumb rules must stay separate: a selector list
  containing an unknown vendor pseudo-element is dropped entirely.
- `color-scheme`: native widgets (select dropdown lists, date pickers,
  checkboxes, autofill) render light-on-dark otherwise. Native picker popups
  cannot be squared; this is the most they can be themed.
- `accent-color`: native checkboxes, radios, and ranges default to browser blue.
- `scrollbar-gutter: stable`: the page scrollbar appearing after data loads
  otherwise narrows the whole layout.

## Core Rules

1. **No rounded corners.** Everything is square, enforced by the base
   stylesheet. Do not add `rounded-*`.
2. **Borders, not shadows.** Separate surfaces with `border` + a neutral border
   color. No `shadow-*` and no `ring-*` (rings are box-shadows). Popovers,
   modals, dropdowns, cards: bordered panels.
3. **Grayscale by default.** Backgrounds, text, borders, and controls are all
   `neutral-*`. A color appears only when it carries meaning (see Accents).
4. **Dense.** Small text (`text-xs` / `text-sm`), `gap-1` to `gap-3`.
   Horizontal padding is `px-3` on every control, row, tab, and nav link so
   their text shares one left edge.
4a. **One gap per stack.** A stacked column of fields, rows, or sections uses a
   single `gap` value for every element in it, including any nested grid or list
   (a `grid gap-3` inside a `flex flex-col gap-3`, never `gap-2` inside `gap-3`).
   Mixed gaps read as misalignment. Same for the space between a control and its
   label: pick one and reuse it.
4b. **One control height.** Every input, select, and button is `h-8`. Buttons
   are `inline-flex items-center justify-center gap-1.5 whitespace-nowrap`.
   Height comes from the class, not from padding + font size + border, so a
   bordered input, a borderless primary button, and a button with an icon all
   line up in one toolbar.
5. **Uppercase micro-headings.** Section titles are
   `text-xs font-semibold uppercase tracking-widest text-neutral-500`.
6. **Monospace for numbers.** Counts, percentages, IDs, timestamps:
   `font-mono text-xs`. Inside an `items-center` row next to `text-sm` text,
   align with `items-baseline` instead.
7. **Interactive elements show `cursor: pointer`** when enabled; disabled
   controls are visibly muted (`disabled:opacity-40`) and not clickable.
8. **Text shrinks, it does not overflow.** Any flex or grid child holding text
   gets `min-w-0` (grid columns use `minmax(0,1fr)`), otherwise `truncate`
   never triggers and the text pushes past its container. Icons and status dots
   in the same row get `shrink-0`, otherwise long text squeezes them to zero
   width. Every `truncate` carries a `title` with the full text.
9. **Focus never clips.** Any `overflow-*` ancestor (scroll regions, `truncate`)
   cuts off anything drawn outside an element's box, so focus is drawn inside
   it:
   - Inputs / selects: `focus:outline-hidden focus:border-neutral-500`.
   - Buttons / links / rows:
     `focus-visible:outline-1 focus-visible:-outline-offset-1 focus-visible:outline-neutral-400`.
10. **No layout shift on async events (hard rule).** When a region's content
   changes because a request resolved, data arrived, or a status / validation
   message appeared, its box must not change size, and nothing may be clipped to
   achieve that. In order of preference:
   - Same structure in every state. Loading / empty / error render the same
     heading, rows, and slots as the populated state with placeholder or blank
     text. A message slot is always in the DOM (`&nbsp;` when empty), never
     mounted on demand.
   - Stacked states. When states differ in shape, render all of them in one grid
     cell: parent `grid`, every state `[grid-area:1/1]`, inactive states
     `invisible`. The box is the size of the largest state, so it neither shifts
     nor clips.
   - Fixed height with scroll, for lists of unknown length. Rows get a fixed
     height (`h-9`, divider included) and the scroll element is an exact
     multiple (`h-[18rem]` for 8 rows) with `overflow-y-auto
     [scrollbar-gutter:stable]`, so the scrollbar appearing does not narrow
     the rows. Put the border on an outer wrapper; a border on the scroll
     element eats 2px and clips the last row. Never `min-h-`, never
     `overflow-hidden` on a fixed height, never hand-summed pixels.
   User-initiated expand/collapse is the only exception; anything the user
   didn't click must never reflow.

## Palette

### Dark (default / dark-only apps)

| Role | Token | Hex |
|------|-------|-----|
| Page background | `bg-neutral-950` | `#0a0a0a` |
| Raised surface (card, modal, popover, input) | `bg-neutral-900` | `#171717` |
| Hover fill on page background | `bg-neutral-900` | `#171717` |
| Hover fill on raised surface | `bg-neutral-800/50` | `#1f1f1f` |
| Primary text | `text-neutral-100` | `#f5f5f5` |
| Secondary text | `text-neutral-400` | `#a3a3a3` |
| Muted / label text | `text-neutral-500` | `#737373` |
| Panel border / divider | `border-neutral-800` | `#262626` |
| Input / control border | `border-neutral-700` | `#404040` |
| Hover border | `border-neutral-600` | `#525252` |
| Focus border / outline | `border-neutral-500` / `outline-neutral-400` | `#737373` / `#a3a3a3` |

A hover fill must never equal the divider color around it: a `neutral-800` row
hover inside `divide-neutral-800` erases the row's dividers on hover.

### Light (dual-theme apps)

Mirror the scale: `bg-neutral-50` page, `bg-white` surface,
`hover:bg-neutral-100`, `text-neutral-900` primary, `text-neutral-600`
secondary, `text-neutral-500` muted, `border-neutral-200` panels,
`border-neutral-300` controls, `border-neutral-400` focus. Drive it with a
`.dark` class on `<html>` (seeded by an inline boot script to avoid flash), not
media queries. Swap the base stylesheet's theme lines for:

```css
html { color-scheme: light; accent-color: var(--color-neutral-900); }
html.dark { color-scheme: dark; accent-color: var(--color-neutral-100); }
*, ::before, ::after { border-color: var(--color-neutral-200); }
.dark *, .dark ::before, .dark ::after { border-color: var(--color-neutral-800); }
* { scrollbar-color: var(--color-neutral-300) transparent; }
.dark * { scrollbar-color: var(--color-neutral-700) transparent; }
```

## Components

### Primary button
```
h-8 px-3 bg-blue-600 text-white hover:bg-blue-500 text-sm font-medium disabled:opacity-40
```
For a strictly monochrome variant, invert instead of coloring:
`bg-neutral-100 text-neutral-900 hover:bg-neutral-200`.

### Secondary button
```
h-8 px-3 border border-neutral-700 text-sm hover:bg-neutral-800 disabled:opacity-40
```

### Input / select
```
h-8 w-full px-3 border border-neutral-700 bg-neutral-900 text-sm
focus:outline-hidden focus:border-neutral-500
```

### Nav link (sidebar / header)
- Inactive: `text-neutral-500 hover:bg-neutral-900 hover:text-neutral-100`
- Active: `bg-neutral-100 text-neutral-900` (inverted block, not an accent color)
- `flex h-9 items-center px-3 text-sm`, square.

### Tabs (underline style)
Scroll wrapper: `overflow-x-auto`
Tab row: `flex w-max min-w-full gap-1 border-b border-neutral-800`
Each tab: `-mb-px border-b-2 px-3 py-1.5 text-sm font-medium whitespace-nowrap`
- Active: `border-neutral-100 text-neutral-100`
- Inactive: `border-transparent text-neutral-500 hover:text-neutral-100`
Optional trailing count: `ml-2 font-mono text-xs text-neutral-500`.

Never `flex-wrap` tabs: a second row strands the first row's underline above
the baseline. Never put `overflow-x-auto` on the bordered row itself: it clips
the 1px of the active underline that overlaps the baseline.

### Modal / popover
```
border border-neutral-700 bg-neutral-900 p-3   (popover)
border border-neutral-800 bg-neutral-900 p-5 flex flex-col w-full max-w-lg max-h-[85dvh]   (modal)
```
The modal body between header and footer is `min-h-0 overflow-y-auto`; without
`min-h-0` a flex column child refuses to shrink and tall content spills out of
the modal. Center the modal in a `fixed inset-0 grid place-items-center p-4`
layer so it never touches the viewport edge. Backdrop: `fixed inset-0
bg-black/40`. No shadow. Close via Escape and backdrop-click.

### List / table
Rows separated by `divide-y divide-neutral-800` inside a
`border border-neutral-800` container. Row:
`flex h-9 items-center gap-2 px-3 text-sm`, text cell `min-w-0 truncate`.
Tables that truncate cells need `table-fixed`.

### Status dot
`h-2 w-2 shrink-0` (square), color by state (see Accents), `animate-pulse`
while pending.

## Accents

Color is reserved for state. Never decorative, never brand.

| Meaning | Token |
|---------|-------|
| Success / done / connected | `green-400` text, `green-500` dot |
| In progress / running / primary action | `blue-400` text, `blue-600` button, `blue-400` dot |
| Warning / needs attention | `amber-400` text; `amber-600/30` border + `amber-600/10` fill for banners |
| Error / failed | `red-400` text, `red-400` dot |

Keep at most one accent per view drawing the eye. Body content stays neutral.

## Canvas / chart colors

Plot lines `#d4d4d4` on a `bg-neutral-950` field with a `border-neutral-800`
frame. Playhead / cursor in the accent that matches its meaning (`#f43f5e` for a
scrub head is fine). Axis labels `#737373`.

## Scrollbars

Chrome and Firefox use the `scrollbar-width` / `scrollbar-color` lines in the
base stylesheet. They are set on `*`, not `html`: `scrollbar-width` does not
inherit, so on `html` alone inner scroll regions got full-width bars while the
page got a thin one. Once those properties are set, Chrome ignores
`::-webkit-scrollbar`, so the block below only styles Safari:

```css
::-webkit-scrollbar { width: 10px; height: 10px; }
::-webkit-scrollbar-track { background: transparent; }
::-webkit-scrollbar-thumb {
  background-color: rgb(64 64 64);
  border: 2px solid transparent;
  background-clip: content-box;
}
```
(Light theme: `rgb(212 212 212)` thumb.)

## Checklist

- [ ] Base stylesheet in place (dark variant, default border color, radius,
      color-scheme, accent-color, scrollbar gutter, cursor)
- [ ] No `rounded-*`, `shadow-*`, or `ring-*`
- [ ] Every surface boundary is a neutral border
- [ ] Text, backgrounds, controls are `neutral-*` unless conveying state
- [ ] Every control is `h-8`; every row and nav link is `h-9`; all use `px-3`
- [ ] Section headings are uppercase `tracking-widest text-neutral-500`
- [ ] Numbers are `font-mono`
- [ ] Accent colors only on status/actions, one focal accent per view
- [ ] Enabled controls show pointer cursor; disabled ones are muted
- [ ] Text in flex/grid children has `min-w-0`; icons and dots have `shrink-0`
- [ ] Focus is drawn inside the element (border or negative-offset outline)
- [ ] Hover fills differ from the dividers around them
- [ ] No region reflows on an async event, and nothing clips to prevent it
