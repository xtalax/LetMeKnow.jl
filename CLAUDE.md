# LetMeKnow.jl - a no overhead package that allows you to send desktop notifications from julia

This is a simple julia package that allows the user to send desktop notifications when certain conditions are met, crucially when a certain verbosity level is reached, that will compile out when these conditions are not met at compile time.

This should be as portable as possible and work on mac, windows but especially linux

Keep files under 300 lines and factor the code in to layered reusable pieces, using the DRY principle.

Keep this file updated with key info about architecture, current bugs/ performance issues

Follow this styleguide https://github.com/SciML/SciMLStyle
# EDIT BEYOND HERE

## Architecture

```
src/
  LetMeKnow.jl  - Main module: exports, verbosity system, platform dispatch
  linux.jl     - Linux backend using notify-send
assets/
  julia-logo.png - Bundled Julia logo for notifications
```

### Platform Dispatch
Uses `@static if Sys.islinux()` etc. to include only the relevant backend at compile time. Non-matching platform code is completely eliminated.

### Verbosity System
- Levels: SILENT(0), QUIET(1), NORMAL(2), VERBOSE(3), DEBUG(4)
- Set via `set_verbosity!(level)` or `LETMEKNOW_VERBOSITY` env var
- Notifications with level > current verbosity are suppressed (return false, no syscall)

### Linux Backend
Uses `notify-send` (libnotify CLI). Supports urgency levels (:low, :normal, :critical), timeout, and icons.

## TODO
- [ ] macOS backend (osascript or terminal-notifier)
- [ ] Windows backend (powershell toast or win32 API)
- [ ] Compile-time verbosity max for true zero-overhead elimination

