# LetMeKnow.jl

A zero-overhead Julia package for desktop notifications with verbosity-based filtering.

Get notified when your long-running computations finish, with notifications that compile out completely when not needed.

## Features

- **Zero overhead** - Notifications below verbosity threshold compile out entirely
- **Verbosity levels** - Filter notifications by importance (SILENT, QUIET, NORMAL, VERBOSE, DEBUG)
- **Julia branding** - Notifications display the Julia logo by default
- **Cross-platform** - Linux support now, macOS and Windows coming soon

## Installation

```julia
using Pkg
Pkg.add(url="https://github.com/xtalax/LetMeKnow.jl")
```

### Linux Requirements

Requires `notify-send` (part of libnotify):

```bash
# Debian/Ubuntu
sudo apt install libnotify-bin

# Arch
sudo pacman -S libnotify

# Fedora
sudo dnf install libnotify
```

## Quick Start

```julia
using LetMeKnow

# Simple notification
letmeknow("Build Complete", "Your simulation finished!")

# With urgency level
letmeknow("Warning", "Memory usage high", urgency=:critical)

# Only show in verbose mode
letmeknow("Debug", "Iteration 1000 complete", level=VERBOSE)
```

## Verbosity System

Control which notifications are shown based on importance:

| Level | Value | Use Case |
|-------|-------|----------|
| `SILENT` | 0 | No notifications |
| `QUIET` | 1 | Critical only |
| `NORMAL` | 2 | Standard notifications (default) |
| `VERBOSE` | 3 | Include progress updates |
| `DEBUG` | 4 | Everything |

### Setting Verbosity

```julia
# Programmatically
set_verbosity!(VERBOSE)

# Via environment variable
ENV["LETMEKNOW_VERBOSITY"] = "DEBUG"
# or
ENV["LETMEKNOW_VERBOSITY"] = "4"
```

### Filtering Example

```julia
set_verbosity!(NORMAL)

letmeknow("Important", "This shows", level=NORMAL)     # Shows
letmeknow("Debug info", "This doesn't", level=DEBUG)   # Suppressed
```

## API Reference

### `letmeknow(title, message; kwargs...)`

Send a desktop notification.

**Arguments:**
- `title::String` - Notification title
- `message::String` - Notification body

**Keyword Arguments:**
- `level::Int = NORMAL` - Minimum verbosity level to show this notification
- `urgency::Symbol = :normal` - Urgency level (`:low`, `:normal`, `:critical`)
- `timeout::Int = -1` - Timeout in milliseconds (-1 for system default)
- `icon::String = julia_logo_path()` - Icon path or name

**Returns:** `true` if notification was sent, `false` if suppressed or failed.

### `@letmeknow level title message [kwargs...]`

Macro form for compile-time optimization.

```julia
@letmeknow VERBOSE "Status" "Processing complete"
@letmeknow DEBUG "Debug" "Value is $x" urgency=:low
```

### `set_verbosity!(level::Int)`

Set the global verbosity level.

### `julia_logo_path()`

Returns the path to the bundled Julia logo image.

### `has_notify_send()` (Linux)

Check if `notify-send` is available on the system.

## Examples

### Notify When Simulation Completes

```julia
using LetMeKnow

function long_simulation()
    # ... expensive computation ...
    letmeknow("Simulation Done", "Results ready in output/")
end
```

### Progress Notifications

```julia
set_verbosity!(VERBOSE)

for (i, batch) in enumerate(batches)
    process(batch)
    if i % 100 == 0
        letmeknow("Progress", "Processed $i batches", level=VERBOSE)
    end
end
letmeknow("Complete", "All batches processed")
```

### Custom Icon

```julia
letmeknow("Alert", "Custom notification", icon="/path/to/icon.png")
letmeknow("System", "No icon", icon="")
```

## Platform Support

| Platform | Status | Backend |
|----------|--------|---------|
| Linux | Supported | `notify-send` (libnotify) |
| macOS | Planned | `osascript` / terminal-notifier |
| Windows | Planned | PowerShell toast |

## License

MIT
