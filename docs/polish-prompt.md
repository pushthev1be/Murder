You are a senior product designer and front-end engineer. Give **murder** a full visual polish pass, so it looks and feels like a flagship desktop product from a well-funded team (think Linear, Raycast, Arc, Warp): calm, precise, confident, with no rough edges anywhere. Build it; don't just describe it.

## What murder is
A Windows desktop app that puts every AI session in one window: Claude Code, Codex and shell terminals, plus snapped ChatGPT/Claude app windows, arranged in resizable split panes. The user stays the filter between agents. The name refers to a group of crows ("a murder").

- Code: `C:\Users\PUSH.DESKTOP-3JDAULT\Downloads\Murder-main\Murder-main`
- UI: `public/index.html`, `public/style.css`, `public/app.js` (plain JS, no framework, no build step), with xterm.js terminals
- Server: `server.js` (Node). Window snapping: `winhelper.cs`. Read `README.md` and `docs/usability-test-notes.md` first.

## Brand (fixed: build around it, don't redesign it)
- The logo is a pixel-art crow with a lowercase blocky "murder" wordmark: `public/logo.png`, `public/logo-dark.png`, `public/icon.png`. The original is `docs/murder-logo-full.png`.
- Logo colours: ink `#0c0b0e`, perch red `#f03812`, bone `#f0e8d8`, wing grey `#444444`.
- Personality: dark-humoured, precise, a little retro. **The pixel art is only for the logo and small accents** (e.g. empty states, a loading crow, the status legend). Everything else stays modern and crisp, never "8-bit everything".
- Today's accent is Claude orange `#d97757`, with four backgrounds: Milk, Sand, Peach and Ember (dark). Either keep orange as the action colour or move to the perch red. Decide, justify it in one line, and apply it consistently. Keep all four backgrounds, and make **Ember a first-class dark theme**, not an inverted afterthought.

## What to polish (all of it)
1. **Design tokens:** one system in `:root` (and per background) for colour, a type scale, 4/8 px spacing, radii, elevation and motion durations/easings. No hard-coded colours, sizes or shadows anywhere else.
2. **Typography:** a deliberate pairing, e.g. Inter or Geist for the UI and JetBrains Mono or Geist Mono for terminals and paths, loaded from Google Fonts with system fallbacks. Tabular numbers for counts. Clear hierarchy in the header, sidebar groups, pane titles and metadata.
3. **Header:** logo, background picker, "Show all running", "Park all", "+ New conversation". Fix the alignment, give the buttons a primary/secondary/ghost hierarchy, and turn the background picker into a refined segmented control.
4. **Sidebar:** project groups and session rows with status dots (working, needs you, idle, not running), hover and selected states, the "Running elsewhere" group, drag affordances, and the status legend. Rows should feel like a native list: tight, aligned, with truncation done right and subtle motion.
5. **Panes:** header (provider icon, title, status, tools), the focused state, the divider look and its hit area, and drop-zone hints while dragging. Polish the empty-stage state and the "screen is full" messages. Make the terminal theme match each background.
6. **States:**
   - Each conversation pane: "isn't running / Start", "Opening ChatGPT…", "This window has closed", the live transcript view, and the web-chat scratchpad.
   - Feedback: toasts and the offline banner ("Lost connection… Reconnecting").
   - Overlays: dialogs (New conversation, New/Edit project), the context menus, and the drag ghost.
7. **Motion:** 120–200 ms ease-out on hover, focus and menu open; panes animate on split, swap and expand; a subtle pulse on the "working" dot. Respect `prefers-reduced-motion`.
8. **Accessibility:** WCAG AA contrast on all four backgrounds, a visible `:focus-visible` style everywhere, keyboard-usable menus (arrow keys, Enter, Esc, focus returns to the trigger), real `<button>` elements, and `aria-label`s on icon buttons.
9. **Icons:** one consistent stroke icon set (Lucide-style, 1.5 px stroke, 16/20 px), inline SVG. Replace the mixed glyphs.

## Hard constraints
- **Don't break behaviour.** Keep every id, class and data attribute that `app.js` queries (`#layoutRoot`, `#sessionList`, `.pane`, `.pane-head`, `.pane-body`, `.pane-title .p/.dot/.st`, `.item`, `.divider`, `#menu .mi`, `#toast`, `#dropHint`, `.overlay`, `.ext-card`, `.swatch[data-ground]`, `.brand-logo.light/.dark`, `body.offline`). If you must rename something, update `app.js` too.
- **Snapped windows are real OS windows on top of pane bodies.** Nothing drawn inside the page can appear above them. So toasts, banners and badges must sit outside `.pane-body` areas (the header or title row). Menus and dialogs already hide snapped windows while open, so keep that wiring (`hideDocked`).
- Pane minimum size is 300 × 200, and pane chrome height is a JS constant (`PANE_CHROME_H = 48`). If the pane header height changes, update that constant.
- No framework and no build step. External CSS only from Google Fonts; no other CDNs. Keep it fast: the sidebar re-renders often.
- The logo and icon are also embedded as data URIs in `index.html`. If you touch the logo files, re-embed them.

## How to work and verify
- **Never restart the live desk on port 47821.** It stops the user's running sessions. Test with an isolated instance:
  `set DESK_PORT=47900& set DESK_DATA=%TEMP%\murder-test& set DESK_DEMO=1& node server.js --no-open`
  then open the URL it prints. Demo mode never opens real windows.
- Take screenshots of every state above on all four backgrounds at 1500×920 and 900×600 (Playwright is installed for Python). Compare before and after, and iterate until nothing looks unfinished.
- Re-run the existing checks: the scripts that produced `docs/usability-test-notes.md` were throwaway files in a temporary folder and won't exist on disk any more. So redo the flows that file lists under "Checked and fine" and "Fixes" on the test instance: drag to split, swap, divider resize, expand/park, Send selection, dialogs, shortcuts, offline banner.

## Deliver
1. The polished UI, built.
2. A short design note in `docs/design-system.md`: tokens, type, colour decisions, motion rules and component states.
3. A before/after screenshot set in `docs/screenshots/polish/`.
4. A list of anything you chose not to change, and why.
