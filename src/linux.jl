# Linux notification backend using notify-send (libnotify)

"""
    linux_notify(title, message; urgency=:normal, timeout=-1, icon="")

Send a desktop notification on Linux using notify-send.

# Arguments
- `title`: Notification title
- `message`: Notification body
- `urgency`: One of :low, :normal, :critical
- `timeout`: Timeout in milliseconds (-1 for default)
- `icon`: Icon name or path (optional)
"""
function linux_notify(title::AbstractString, message::AbstractString;
                      urgency::Symbol=:normal, timeout::Int=-1, icon::AbstractString="")
    cmd = ["notify-send"]

    # Set urgency level
    if urgency in (:low, :normal, :critical)
        push!(cmd, "-u", string(urgency))
    end

    # Set timeout if specified
    if timeout >= 0
        push!(cmd, "-t", string(timeout))
    end

    # Set icon if specified
    if !isempty(icon)
        push!(cmd, "-i", icon)
    end

    push!(cmd, title, message)

    try
        run(pipeline(Cmd(cmd), devnull))
        return true
    catch e
        @warn "Failed to send notification" exception=e
        return false
    end
end

"""
    has_notify_send()

Check if notify-send is available on the system.
"""
function has_notify_send()
    try
        success(`which notify-send`)
    catch
        false
    end
end
