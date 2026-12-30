hl.monitor({
    output   = "DP-1",
    mode     = "1920x1080@60",
    position = "0x0",
    scale    = 1,
})

-- Графический планшет только на первом мониторе
hl.device({
    name   = "opentabletdriver-virtual-artist-tablet",
    output = "HDMI-A-1",
})
