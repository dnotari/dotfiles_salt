hl.on("hyprland.start", function()
{% if salt['file.file_exists']('/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1') %}
    -- Polkit authentication agent
    hl.exec_cmd("/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1")
{% elif salt['file.file_exists']('/usr/libexec/xfce-polkit') %}
    -- Polkit authentication agent
    hl.exec_cmd("/usr/libexec/xfce-polkit")
{% endif %}

    -- Notification daemon
    hl.exec_cmd("dunst")

    -- Status bar
    hl.exec_cmd("pkill ashell; sleep 1; ashell")

    -- Idle daemon
    hl.exec_cmd("hypridle")

    -- Wallpaper
    hl.exec_cmd("swaybg -m fill -i /home/deckard/.wallpaper/wallhaven-blackhole.png")
end)
