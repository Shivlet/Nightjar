
# Nightjar

Nightjar is a privacy-first web browser built on the [Ladybird](https://ladybird.org) engine, an independent engine
that isn't based on Chromium, Gecko or WebKit.

Nightjar is open source under the BSD 2-Clause license (see [`LICENSE`](LICENSE)), the same license as Ladybird.
Ladybird's copyright notice and license text are kept in [`LICENSE-LADYBIRD`](LICENSE-LADYBIRD) and ship with
Nightjar. Nightjar does not use the Ladybird name or logo for itself.

Contributions are welcome: see [`CONTRIBUTING.md`](CONTRIBUTING.md).

## What Nightjar changes so far

| Area | Change |
|---|---|
| Site shortcuts | `@docs` goes to a page; `@xda pixel 9` puts the text in the URL's `%s`. Managed in Settings → Search → Site shortcuts. Shown as "Go to …" in the address bar's suggestions. |
| Name and icon | "Nightjar" wherever people see the browser's name; Nightjar logo; `Nightjar.exe` on Windows with icon and file details. |
| Separate profile | Profiles, settings and crash reports live in `Nightjar` folders, never in a Ladybird install's folders. |
| No calls home | No crash or compatibility reports, update checks, feedback button or default bookmarks that reach Ladybird's servers. |
| Privacy defaults | Ad, tracker and cookie-banner blocking on (EasyList, EasyPrivacy, EasyList Cookie); Global Privacy Control on; crash reports never sent; DuckDuckGo as the search engine. |
| Performance default | Tabs hidden for an hour are unloaded to free memory (upstream: two hours). |
| Windows | Opens as a normal windowed app, without the console window (`-DNIGHTJAR_WINDOWS_CONSOLE=ON` brings it back for debugging). |
| Armored look | Two color themes, Armor (gunmetal and visor cyan, the default) and Thruster (gunmetal and amber), dark out of the box. Tabs are armor plates with cut corners and a glowing visor line on the selected tab; menus, fields and buttons are hard-edged. The browser's own pages share `nightjar-armor.css`: gunmetal plates, a targeting grid, condensed cockpit headings (Bahnschrift on Windows). The new tab page is a cockpit display. The logo and page emblem are original armored designs. |

## Building on Windows

Put `build-windows.ps1` and the `patches` folder in the same folder, then in PowerShell:

```powershell
powershell -ExecutionPolicy Bypass -File build-windows.ps1 -InstallTools   # once, in an Administrator PowerShell
powershell -ExecutionPolicy Bypass -File build-windows.ps1 -Run
```

The first build downloads and compiles every third-party library and takes a few hours. Ladybird's own native
Windows build is experimental, so expect to fix Windows-specific build errors and bugs before a public release.

## Before a public release

These placeholders use the reserved `.invalid` domain so they can never reach anyone else's server:

- `Libraries/LibWebView/UpdateCheck.h` and `UpdateCheck.cpp`: Nightjar's release feed and release page. Then configure
  with `-DLADYBIRD_ENABLE_UPDATE_CHECK=ON`.
- `Libraries/LibWebView/ReportSubmission.cpp`: Nightjar's crash report server, if Nightjar runs one.
- `Libraries/LibWebView/WebCompatReport.cpp`: Nightjar's support page for broken sites.
- `UI/Qt/nightjar.rc`: company name and version.
- A code-signing certificate for `Nightjar.exe` and an installer, so Windows SmartScreen doesn't warn on download.

Internal identifiers such as `org.ladybird.*`, `resource://ladybird/` and the User-Agent string stay as upstream has
them, so websites and Ladybird's tooling keep working.

## Taking in Ladybird's updates

```bash
git fetch upstream
git rebase upstream/master          # fix any conflicts in Nightjar's commits
python Meta/nightjar/rebrand.py     # rename any new user-visible "Ladybird" text
git commit -am "Rebrand new upstream text"
git format-patch upstream/master -o patches
```

Then update `$UpstreamCommit` in `build-windows.ps1` to the new upstream commit.

## Still to build

1. Forced dark mode: Ladybird already has a global switch (Settings → Appearance) and per-site exceptions; check it
   on real sites and polish.
2. Read Later list: a toolbar button, a sidebar list and a "mark as read" action.
3. Adaptable tab management: tab groups, automatic grouping by site, and grouping suggestions (vertical tabs and
   tab unloading already exist).
4. More armor: armored menus and popovers drawn with cut corners (Qt stylesheets only round corners), and a boot
   animation at startup.
