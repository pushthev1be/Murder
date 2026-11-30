# murder design system

Everything visual lives in `public/style.css`. Its token block comes first: shared values, then one
override block per background. Components below it use only tokens. Before/after screenshots of
every state are in `docs/screenshots/polish/`.

## Brand

- **Logo:** pixel crow plus a lowercase "murder" wordmark. The files are `public/logo.png`,
  `public/logo-dark.png` (Ember) and `public/icon.png` / `public/icon-dark.png` (crow only).
  `index.html` embeds them as data URIs, so the page works without a server restart. If you
  regenerate the PNGs, re-embed them.
- **Brand colours:** `--brand-ink #0c0b0e`, `--brand-perch #f03812`, `--brand-bone #f0e8d8`.
  Pixel art appears only in the logo and the empty-stage crow; everything else is modern and crisp.
- **Action colour:** stays **Claude orange**, because it was the user's explicit choice. Perch red
  is a brand mark, not a UI colour, so actions never compete with the logo.
  - `--accent-fill #d97757` is for rings, bars, highlights and selection.
  - `--accent-solid #b8532f` goes behind white text (4.9 : 1).
  - `--accent` is for orange text and icons.

## Backgrounds

There are four: **Milk** (default), **Sand**, **Peach** and **Ember** (dark). Each one redefines
the same surface tokens: `--bg`, `--stage`, `--surface`, `--surface-2`, `--sidebar`, `--raised`,
`--line`, `--line-strong`, `--text`, `--text-2`, `--muted`, `--faint`, `--hover`, `--press`,
`--select`, `--select-2`, `--term-bg` and the shadows.

Ember is designed in its own right:
- lifted surfaces (`--raised`) and deeper shadows;
- lighter status colours;
- the cream logo and crow;
- terminals that take the pane's own background.

Measured contrast (WCAG):

| | muted on sidebar | text on pane | button text |
|---|---|---|---|
| Milk | 5.2 | 16.7 | 4.9 |
| Sand | 5.4 | 14.6 | 4.9 |
| Peach | 6.1 | 15.0 | 4.9 |
| Ember | 6.4 | 14.6 | 4.9 |

## Type

- **Interface:** Inter, loaded from Google Fonts, falling back to Segoe UI Variable, then
  system-ui. Features `cv11 ss01 ss03` are on, with tabular numbers for counts.
- **Code:** Cascadia Mono (it ships with Windows Terminal, so the terminals' character grid is
  measured right from the first frame), falling back to JetBrains Mono, then Consolas.
- **Scale:** 11 / 12 / 13 / 13.5 (body) / 15 / 18 px.
- **Weights:** 400 (body), 500 (labels and rows), 600 (titles and buttons), 700 (the brand fallback only).
- Small uppercase labels (sidebar heading, menu headers, transcript speaker) use .05–.07em tracking.

## Space, shape, elevation

- **Spacing:** a 4 px grid (`--s1` 4 to `--s8` 32).
- **Control heights:** 32 px (buttons), 26 px (chips), 36 px (dialog inputs), 28 px (icon buttons).
- **Radii:** 5 (kbd and code), 7 (icon buttons and rows), 9 (buttons and inputs), 12 (panes, cards
  and menus), 16 (dialogs and the empty stage), pill (status, chips, background picker).
- **Shadows:** `--shadow-1` for controls, `--shadow-2` for panes and cards, `--shadow-3` for menus,
  dialogs and toasts.

## Motion

- **Durations:** `--t-fast` 120 ms (hover, press), `--t-med` 180 ms (focus rings, toasts, dialogs,
  dividers) and `--t-slow` 260 ms.
- **Easing:** everything uses `--ease-out` (`cubic-bezier(.2, .8, .2, 1)`).
- **Status dots:** "working" sends out a soft ring.
- **"Opening ChatGPT…" card:** its icon breathes.
- **Menus:** scale in from 97 %.
- **Panes don't animate in.** The stage is rebuilt on every change, so an entrance animation would
  replay constantly.
- `prefers-reduced-motion` turns all of it off.

## Components and states

- **Top bar:** the logo, then a segmented background picker, then ghost buttons with icons, then
  the primary "New conversation" button with its shortcut shown.
- **Sidebar rows:**
  - Hover shows a light fill.
  - **On screen** shows a thin grey bar.
  - **Focused pane** shows a filled row with an orange bar.
  - Action buttons appear on hover or focus.
  - Statuses show as pill badges ("needs you", or "new output" in grey).
- **Status dots:** working (blue, pulsing), needs you (orange with a halo), idle (grey), stopped
  (hollow ring), closed (dashed ring).
- **Panes:**
  - 12 px radius and `--shadow-2`. When focused, a 70 % orange border plus a 3 px orange halo.
  - 46 px header, so `PANE_CHROME_H = 48` in `app.js` is unchanged.
  - Dividers have a 12 px hit area and show a 2 px orange line on hover or drag.
- **Pane bodies:**
  - **Not running:** a floating card over the blurred terminal.
  - **Web chat:** a monospace link field and a scratchpad.
  - **Outside windows:** an icon card for snapped, closed or app windows.
  - **Live transcript:** your messages as right-aligned bubbles, tool steps as monospace lines.
- **Overlays:**
  - **Menus:** real `<button role="menuitem">` items. Arrows, Home and End move, Enter runs an item,
    Esc closes and returns focus, and Tab leaves.
  - **Dialogs:** a blurred backdrop, 36 px inputs and pill choices for the kind.
- **Toasts and the offline banner** sit just under the top bar, outside every pane body, because a
  snapped window covers anything drawn inside a pane.
- **Accessibility:** every icon button gets an `aria-label` from its tooltip (in `h()` in `app.js`),
  and `:focus-visible` draws a 2 px orange outline everywhere.

## Not changed, and why

- **Pane header height:** 46 px, so the layout maths (`PANE_CHROME_H`) and the snapped-window
  sizing stay exactly as tested.
- **Terminal font:** Cascadia Mono, not a web font. xterm measures its character grid once when it
  opens, so a late-loading font would misalign it.
- **Snapping, menus over snapped windows (`hideDocked`), the layout engine and all behaviour:**
  untouched. Every earlier test passes again (drag/split/swap, dividers, shortcuts, Send selection,
  dialogs, offline, two-window saves).
- **Inter needs internet the first time.** Offline, the desk falls back to Segoe UI, which looks
  close.
