# Contributing to Nightjar

Thanks for helping make Nightjar better. Bug fixes, Windows build fixes, new features and theme work are all welcome.

## How to send a change

1. Fork this repository on GitHub and clone your fork.
2. Create a branch for your change: `git checkout -b fix-tab-crash`.
3. Make your change and build Nightjar to check it works (see below).
4. Commit with a short message that says what changed and why.
5. Push the branch to your fork and open a pull request against `main`.

Keep each pull request to one fix or feature, so it's quick to review. For a big change, open an issue first so we can
agree on the approach before you put in the work.

## Building on Windows

Nightjar is built from Ladybird plus the patches in the `patches` folder. In PowerShell:

```powershell
powershell -ExecutionPolicy Bypass -File build-windows.ps1 -InstallTools   # once, in an Administrator PowerShell
powershell -ExecutionPolicy Bypass -File build-windows.ps1 -Run
```

The first build compiles every third-party library and can take a few hours. Ladybird's native Windows build is
experimental, so Windows build fixes are especially valuable.

## Changing Nightjar's code

Nightjar's changes live as patch files in `patches`, generated from a Ladybird checkout:

1. Apply the patches to a Ladybird checkout at the commit set in `$UpstreamCommit` in `build-windows.ps1`.
2. Make your change there and commit it.
3. Regenerate the patches: `git format-patch upstream/master -o patches`.
4. Include the updated `patches` folder in your pull request.

## Good places to start

- Issues labeled `good first issue`
- The "Still to build" list in the README: forced dark mode polish, a Read Later list, tab management and more armor
- Testing Nightjar on real sites and reporting what breaks

## Reporting bugs

Open an issue with your Windows version, what you did, what you expected and what happened. A screenshot or crash
log helps a lot.

## Privacy rules

Nightjar never calls home. Don't add analytics, telemetry or requests to any server unless the user turns it on.

## License

Nightjar is BSD 2-Clause licensed (see `LICENSE`). By sending a pull request, you agree your contribution is released
under the same license. Keep Ladybird's copyright notice and `LICENSE-LADYBIRD` intact.
