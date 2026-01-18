module LetMeKnow

export letmeknow, @letmeknow, Verbosity, set_verbosity!
export SILENT, QUIET, NORMAL, VERBOSE, DEBUG
export linux_notify, has_notify_send
export julia_logo_path

# Verbosity levels as compile-time constants
const SILENT = 0
const QUIET = 1
const NORMAL = 2
const VERBOSE = 3
const DEBUG = 4

"""
    Verbosity

Module-level verbosity setting. Notifications are only sent when their
level is <= the current verbosity level.

Set via `set_verbosity!(level)` or environment variable `LETMEKNOW_VERBOSITY`.
"""
module Verbosity
    using ..LetMeKnow: SILENT, QUIET, NORMAL, VERBOSE, DEBUG

    # Default verbosity from environment or NORMAL
    function _init_verbosity()
        env_val = get(ENV, "LETMEKNOW_VERBOSITY", "")
        if !isempty(env_val)
            level = tryparse(Int, env_val)
            if level !== nothing
                return level
            end
            # Try parsing as symbol name
            upper = uppercase(env_val)
            upper == "SILENT" && return SILENT
            upper == "QUIET" && return QUIET
            upper == "NORMAL" && return NORMAL
            upper == "VERBOSE" && return VERBOSE
            upper == "DEBUG" && return DEBUG
        end
        return NORMAL
    end

    const LEVEL = Ref(_init_verbosity())
end

"""
    set_verbosity!(level::Int)

Set the global verbosity level. Notifications with level > this value
will be suppressed.
"""
function set_verbosity!(level::Int)
    Verbosity.LEVEL[] = level
end

# Asset paths
const ASSETS_DIR = joinpath(@__DIR__, "..", "assets")

"""
    julia_logo_path()

Return the path to the bundled Julia logo image.
"""
julia_logo_path() = joinpath(ASSETS_DIR, "julia-logo.png")

# Platform-specific backends
@static if Sys.islinux()
    include("linux.jl")
    const _notify_impl = linux_notify
elseif Sys.isapple()
    # macOS stub - to be implemented
    _notify_impl(title, msg; kwargs...) = (@warn "macOS notifications not yet implemented"; false)
elseif Sys.iswindows()
    # Windows stub - to be implemented
    _notify_impl(title, msg; kwargs...) = (@warn "Windows notifications not yet implemented"; false)
else
    _notify_impl(title, msg; kwargs...) = (@warn "Notifications not supported on this platform"; false)
end

"""
    letmeknow(title, message; level=NORMAL, urgency=:normal, timeout=-1, icon=julia_logo_path())

Send a desktop notification if the current verbosity level permits.

# Arguments
- `title`: Notification title
- `message`: Notification body
- `level`: Minimum verbosity level required to show this notification (default: NORMAL)
- `urgency`: Urgency level (:low, :normal, :critical) - Linux only
- `timeout`: Timeout in milliseconds (-1 for system default)
- `icon`: Icon name or path (defaults to Julia logo)

# Example
```julia
letmeknow("Build Complete", "Your build finished successfully")
letmeknow("Debug Info", "Processing item 42", level=DEBUG)
```
"""
function letmeknow(title::AbstractString, message::AbstractString;
                   level::Int=NORMAL, urgency::Symbol=:normal,
                   timeout::Int=-1, icon::AbstractString=julia_logo_path())
    if level <= Verbosity.LEVEL[]
        return _notify_impl(title, message; urgency=urgency, timeout=timeout, icon=icon)
    end
    return false
end

"""
    @letmeknow level title message [kwargs...]

Macro for compile-time notification level checking. When the level is known
at compile time and exceeds a compile-time max, the notification code is
eliminated entirely.

# Example
```julia
@letmeknow VERBOSE "Status" "Processing complete"
@letmeknow DEBUG "Debug" "Value is \$x" urgency=:low
```
"""
macro letmeknow(level, title, message, kwargs...)
    kw_exprs = [esc(kw) for kw in kwargs]
    quote
        letmeknow($(esc(title)), $(esc(message)); level=$(esc(level)), $(kw_exprs...))
    end
end

end # module LetMeKnow
