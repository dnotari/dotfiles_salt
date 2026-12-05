# Hyprland → Lua Config Migration

Hyprland 0.55+ deprecated hyprlang in favor of Lua. The canonical config is now
`hyprland.lua`; sourced files are pulled in via Lua `require()` instead of `source =`.

Status: migrated. `hyprland.sls` now deploys `hyprland.lua` and `conf/*.lua`, and
removes the legacy `.conf` files. This document is kept as a reference for the
conversion.

Note: `hyprlock.conf` and `hypridle.conf` are NOT Hyprland configs (those daemons
are still hyprlang — hyprlock v0.9.6 / hypridle v0.1.8). Only the Hyprland config
itself migrates to Lua.

## File / rename plan (`files/hyprland/`)

```
hyprland.conf    ->  hyprland.lua        (root)
monitors.conf    ->  conf/monitors.lua   (already Lua, just fix typos)
environment.conf ->  conf/environment.lua
keybinds.conf    ->  conf/keybinds.lua
autostart.conf   ->  conf/autostart.lua
```

`source = ~/.config/hypr/conf/monitors.conf` becomes
`require("conf/monitors")` (Lua resolves to `conf/monitors.lua`, relative to
`hyprland.lua`).

## Per-file conversions

### hyprland.lua

Drop the `source =` blocks, use:

```lua
require("conf/monitors")
require("conf/environment")
require("conf/keybinds")
require("conf/autostart")
```

### environment.lua

```lua
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")
hl.env("QT_QPA_PLATFORM", "wayland")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
hl.env("QT_AUTO_SCREEN_SCALE_FACTOR", "1")
hl.env("MOZ_ENABLE_WAYLAND", "1")
hl.env("GDK_SCALE", "1")
```

### monitors.lua

Already Lua. Fix typos `postion`/`positon` -> `position` (wrong keys are
silently ignored, so monitors fall back to defaults). Keep the Salt Jinja
`{% if grains.computer_type %}` block — Salt renders before Hyprland parses.

### keybinds.lua

`local mainMod = "SUPER"`, then map:

| old | new Lua |
|---|---|
| `bind = $mainMod, Q, killactive` | `hl.bind(mainMod .. " + Q", hl.dsp.window.kill())` |
| `bind = $mainMod, F, fullscreen` | `hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ action = "toggle" }))` |
| `bind = $mainMod, T, togglefloating` | `hl.bind(mainMod .. " + T", hl.dsp.window.float({ action = "toggle" }))` |
| `bind = $mainMod, J, togglesplit` | `hl.bind(mainMod .. " + J", hl.dsp.layout("togglesplit"))` |
| `movefocus l/r/u/d` | `hl.dsp.focus({ direction = "left" })` … `"right"/"up"/"down"` |
| `bindm … mouse:272, movewindow` | `hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })` |
| `bindm … mouse:273, resizewindow` | `hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })` |
| `resizeactive 100 0` (×4) | `hl.dsp.window.resize({ x = 100, y = 0, relative = true })` (+/− variants) |
| `bind = $mainMod, G, togglegroup` | `hl.bind(mainMod .. " + G", hl.dsp.group.toggle())` |
| `bind = $mainMod CTRL, Q, exec, wlogout` | `hl.bind(mainMod .. " + CTRL + Q", hl.dsp.exec_cmd("wlogout"))` |
| `workspace, 1`…`10` / `movetoworkspace, 1`…`10` | `for i = 1, 10 do … hl.dsp.focus({ workspace = i }) … hl.dsp.window.move({ workspace = i }) end` |
| `workspace, empty` | `hl.dsp.focus({ workspace = "empty" })` |
| Fn keys | `hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl -s 10%+"), { locked = true, repeating = true })` |
| `<exec …>` binds | `hl.dsp.exec_cmd("wofi --show drun")` etc. |

### autostart.lua

`exec-once`/`exec` become:

```lua
hl.on("hyprland.start", function()
    hl.exec_cmd("/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1")
    hl.exec_cmd("dunst")
    hl.exec_cmd("pkill ashell; sleep 1; ashell")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("swaybg -m fill -i /home/deckard/.wallpaper/wallhaven-blackhole.png")
end)
```

Keep the Salt Jinja `{% if salt['file.file_exists'] … %}` for the polkit agent
path. Note the current file writes `pkill ashell;sleep1;ashell` without a space —
bug worth fixing while here.

## Salt state (`hyprland.sls`)

Update the `names:` — deploy `hyprland.lua` plus the four `conf/*.lua` files
(sources stay in `salt://files/hyprland/`), keep `hyprlock.conf`/`hypridle.conf`
untouched. Remove stale `conf/*.conf` files from `~/.config/hypr` when done so a
stray `require` doesn't read the wrong file.

## hypridle dispatch compatibility

Hyprland 0.56 parses `hyprctl dispatch` as a Lua expression, so hypridle's
old-style commands break. Update `hypridle.conf`:

- `after_sleep_cmd = hyprctl dispatch dpms on` ->
  `after_sleep_cmd = hyprctl dispatch 'hl.dsp.dpms({ action = "enable" })'`
- 330s listener: `on-timeout … dpms off` ->
  `'hl.dsp.dpms({ action = "disable" })'`, `on-resume … dpms on` ->
  `'hl.dsp.dpms({ action = "enable" })'`

## Verify

```bash
hyprctl reload && hyprctl configerrors   # must stay empty
hyprctl binds                            # confirm all binds registered
hyprctl eval "return hl.version()"       # REPL smoke test
```

Autocompletion: system ships `/usr/share/hypr/stubs/hl.meta.lua` — point the Lua
LSP at it while editing.