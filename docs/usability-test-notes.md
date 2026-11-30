# Usability / break-it test notes (2026-11-29)

How it was tested: an isolated copy of the desk on port 47900 with its own data folder in demo mode
(no real sessions or windows touched), driven by Playwright (headless Chromium) with real clicks,
drags, typing, reloads, server kills and restarts. The window helper was driven directly against two
throwaway WinForms windows (a fake desk and a fake app). Scripts: `harness.py`, `t2.py`, `t3.py`,
`t_helper.py` in the session scratchpad.

## Found (ordered by how much they hurt)

| # | What breaks | How to reproduce | Severity |
|---|---|---|---|
| 1 | **Fresh install never starts.** `start.vbs` redirects the log into `data\desk.log` before the server has created `data\`, so `cmd` fails and nothing opens, silently. Same silent nothing if Node or `npm install` is missing. | Unzip, `npm install`, `start.cmd` | High |
| 2 | **A damaged `state.json` wipes every conversation and layout.** A file that fails to parse is replaced with the defaults and overwritten on the next save, with no backup. | Truncate `data\state.json` (as a crash mid-write would), start | High |
| 3 | **Unsnap minimizes the window instead of putting it back** after it was parked once (expand another pane and restore, or park and re-show). The helper records "was minimized" when it re-snaps the window it minimized itself; its saved position is the off-screen minimized spot. | Helper: snap → park → snap → unsnap; window ends minimized at -32000,-32000 | High |
| 4 | **Blank, unclosable panes.** A pane for an outside window/session that closed before a restart renders as an empty box with no header (no Remove button) whenever nothing else is running elsewhere. | Layout containing `x-…` ids, nothing discovered | Medium |
| 5 | **Shortcuts don't work from inside a terminal.** Ctrl+Alt+Enter (expand) fires twice (xterm's handler and the page's) and cancels itself; Ctrl+Alt+N opens the dialog twice. Works from a pane header. | Click into a terminal, Ctrl+Alt+Enter | Medium |
| 6 | **Wrong status after the server restarts.** Parked sessions keep showing idle/working though their processes died; "Show all running" and Send selection trust that. | Park a running terminal, restart the server, look at the sidebar dot | Medium |
| 7 | **No sign the server is gone.** With the server down, clicking Start/typing does nothing, no message; the Start overlay even disappears. | Kill the server, click Start fresh | Medium |
| 8 | **Menus, confirm/rename prompts and toasts can be hidden behind a snapped window** (it is kept above the desk, and these are drawn inside the page). E.g. the "Move into desk?" confirm or a pane's ⋯ menu over a snapped ChatGPT pane. | By design of snapping; confirmed from the code | Medium |
| 9 | **Names made of spaces are accepted** for conversations and projects, giving rows with no title. | Type "   " as the name | Low |
| 10 | **Missing folder is silent.** A conversation/project whose folder doesn't exist quietly starts in your home folder. | Folder `C:\nope\missing` | Low |
| 11 | Snapped pane card says "Pop out puts the window back" but the button is called **Unsnap**. | Snap a window | Low |
| 12 | Menus can't be used with the keyboard (no focus, arrows do nothing). | Open ⋯, press ↓ Enter | Low |
| 13 | If the helper process crashes, snapped windows keep the blended look (no shadow) until the app restarts. | Kill winhelper.exe | Low |

Found while re-testing the fixes:

| # | What breaks | How to reproduce | Severity |
|---|---|---|---|
| 14 | **Two desk windows can delete each other's work.** Each save sent the whole desk, and the server treated anything missing as deleted (and stopped its process). A window saving a slightly old copy removed a conversation just made in the other window; a window receiving the other's copy dropped its own unsaved new conversation; an old copy could also bring back a deleted one, and drop scratchpad notes. | Two windows; create in one while the other saves | High |

## Fixes (all re-tested with the same scripts)

| # | Fix | Verified |
|---|---|---|
| 1 | `start.vbs` creates `data\` first, and shows a message box if Node or the packages are missing | Code review only: running it would start a second desk next to yours |
| 2 | Every save also writes `state.json.bak`; a file that won't load is kept as `state.broken-<time>.json` and the backup is loaded; saves with no projects are refused | Truncated file → conversations come back |
| 3 | Helper remembers a parked window's real original position/state and gives that back on Unsnap | Snap → park → snap → unsnap: back at its original spot, not minimized, normal frame |
| 4 | Closed outside windows/sessions always get a proper pane ("Closed window" / "Closed Claude Code session") with Remove pane, and Resume it here for Claude Code | Layout with unknown ids → two removable panes |
| 5 | A shortcut handled inside a terminal no longer also reaches the page | Ctrl+Alt+Enter expands and restores from a terminal; Ctrl+Alt+N opens one dialog |
| 6 | The server sends real statuses whenever a desk window (re)connects | After a restart, dead sessions show "not running" |
| 7 | Banner "Lost connection to the desk server. Reconnecting…" while it's down; Start/typing say they didn't go through, and the Start box stays | Server killed → banner + message; banner gone when it's back |
| 8 | Snapped windows are tucked behind the desk while a menu over them, a dialog, a confirm/rename prompt or a drag is open (tracked per reason, so one closing doesn't bring them back early); messages moved up above the panes | Bookkeeping smoke-tested in the browser; needs a real snapped window to see |
| 9 | Names must contain something other than spaces | Both dialogs refuse "   " |
| 10 | Starting in a missing folder shows "Folder not found (…), so it started in your home folder instead." (a message, because the console wipes text written into it at start-up) | Message appears |
| 11 | Snapped card says "Unsnap" | — |
| 14 | Saves name what was deleted; the server keeps anything a window simply hasn't seen yet, never lets an old copy bring back something deleted, keeps scratchpad notes, and sends the merged result back; a window with unsaved changes saves before taking the other window's copy | 6 timed races: no conversation or note lost, both sidebars agree; deliberate stale saves can't delete or resurrect |

| 15 | **Another app could sit between the desk and its snapped windows** (reported from real use): the group was only held together while the desk itself was active. Now, while a snapped window is active, the other snapped windows and the desk are kept directly under it; another app either covers the whole group or none of it. Also: demo/test mode no longer opens real chat windows (the test runs had opened example.com windows) | Fake desk + 2 snapped + intruder: snapped A active → A, B, desk, intruder; intruder active → intruder above the whole group |

Not fixed: 12 (keyboard menus) and 13 (helper crash leaves the blended look; a re-snap after the helper restarts clears it).
Known limit: when two windows save layouts at the same moment, the last one decides what's on screen
(conversations themselves are kept and keep running).

## Checked and fine

Typing/echo in terminals and scrollback after reload · screen-full parking (least recently used) ·
drag to split, drag to swap, dropping on itself or the sidebar (no stuck state) · divider limits
(300 px minimum) and double-click to even out · Ctrl+Alt+arrows and Ctrl+Alt+- · Esc closes dialogs ·
removing a running conversation asks first · deleting a project with conversations is refused ·
Send selection pastes as a draft · a command that exits shows the Start overlay · 300-character
titles don't break the layout · double-clicking Create makes one conversation · invalid chat links
are blocked · Ember theme recolours open terminals · small windows scroll instead of squashing ·
two desk windows editing at once didn't lose changes in the races tried.
