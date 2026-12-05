{% if grains.computer_type == "laptop" %}
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = 1,
})
{% elif grains.computer_type == "desktop" %}
hl.monitor({
    output   = "DP-1",
    mode     = "3840x2160@60",
    position = "0x0",
    scale    = 1,
})

hl.monitor({
    output   = "DP-2",
    mode     = "1920x1080@60",
    position = "3840x0",
    scale    = 1,
})
{% endif %}
