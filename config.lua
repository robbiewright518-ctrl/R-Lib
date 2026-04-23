Config = {}

Config.TextUI = {
    position = 'right', -- 'left' | 'right'
    offsetY = 0.0, -- -1.0..1.0 (screen relative)
    defaultKey = 'E',
    defaultIcon = 'E',
    theme = {
        accent = '#00eeff',
    },
    marker = {
        enabled = true,
        type = 1,
        scale = vec3(1.0, 1.0, 0.2),
        color = { 139, 92, 246, 110 },
        bobUpAndDown = false,
        faceCamera = false,
        rotate = false,
        visibleDistance = 25.0,
    },
}

Config.Notifications = {
    position = 'top-right', -- 'top-right' | 'top-left' | 'bottom-right' | 'bottom-left'
    maxVisible = 5,
    defaultDurationMs = 3500,
}

Config.ContextMenu = {
    widthPx = 360,
}
