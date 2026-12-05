/home/deckard/.config/hypr/conf:
    file.directory:
        - user: deckard
        - group: deckard
        - dir_mode: 755
        - makedirs: True
        - recurse:
            - user
            - group
            - mode
            - ignore_dirs

hyprland_config:
    file.managed:
        - user: deckard
        - group: deckard
        - mode: '0755'
        - makedirs: True
        - template: jinja
        - names:
            - /home/deckard/.config/hypr/hyprland.lua:
                - source: salt://files/hyprland/hyprland.lua
            - /home/deckard/.config/hypr/conf/monitors.lua:
                - source: salt://files/hyprland/monitors.lua
            - /home/deckard/.config/hypr/conf/keybinds.lua:
                - source: salt://files/hyprland/keybinds.lua
            - /home/deckard/.config/hypr/conf/environment.lua:
                - source: salt://files/hyprland/environment.lua
            - /home/deckard/.config/hypr/conf/autostart.lua:
                - source: salt://files/hyprland/autostart.lua
            - /home/deckard/.config/hypr/hyprlock.conf:
                - source: salt://files/hyprland/hyprlock.conf
            - /home/deckard/.config/hypr/hypridle.conf:
                - source: salt://files/hyprland/hypridle.conf

hyprland_legacy_cleanup:
    file.absent:
        - names:
            - /home/deckard/.config/hypr/hyprland.conf
            - /home/deckard/.config/hypr/conf/monitors.conf
            - /home/deckard/.config/hypr/conf/keybinds.conf
            - /home/deckard/.config/hypr/conf/environment.conf
            - /home/deckard/.config/hypr/conf/autostart.conf
