# Quickshell desktop: top bar, popovers, control center, notifications

Everything here runs in one Quickshell process (`qs`). It replaces Waybar
(the bar) and SwayNC (notifications + control center).

`~/.config/quickshell` is a symlink to this folder.

## Where everything lives

```
shell.qml                 entry point: a bar per monitor, the panel overlay, toasts
theme/Theme.qml           ALL colors, sizes, radii, fonts (the only file with hex values)
components/               Txt (text), Icon (stroke icon set), Clickable (hover + pointer + 26px hit area)
bar/                      Bar + its modules (launcher, workspaces, focus timer, clock,
                          REC pill, docker/ports pill, layout/wifi/bt/volume/battery, control button)
panels/Overlay.qml        full-screen layer that hosts whichever panel is open (Esc / click outside closes)
panels/                   Docker, Ports and Calendar popovers, NotificationCard, Toasts
panels/control/           control center sections (header, toggles, sliders, stats,
                          dev services, tools, notifications)
services/                 state singletons (Hyprland keyboard layout, docker, ports, notifications,
                          stats, brightness, VPN, night light, caffeine, recorder, dev services, ...)
scripts/                  helpers the services call; each prints JSON or does one action
dev-services.json         the dev services list shown in the control center
```

Runtime state files go in `$XDG_RUNTIME_DIR`: `focus-timer.json`, `recording.json`.

## Running it

- Started by Hyprland: `hl.exec_cmd("qs -d")` in `~/.config/hypr/hyprland.lua`.
- Saving any file here reloads the shell by itself.
- Full restart: `qs kill; qs -d`. Logs: `qs log`.
- Open panels from a key or script:
  `qs ipc call panels toggle control` (also `docker`, `ports`, `calendar`; `qs ipc call panels close`).

## Changing the theme

Edit `theme/Theme.qml`. Every component reads its colors and sizes from there.
Sizes are CSS pixels at 1x (Hyprland's scale is applied on top). `surfaceAlpha`
sets the translucency that Hyprland blurs; the blur itself is the
`hl.layer_rule({ name = "qs-blur", ... })` in `hyprland.lua`.

## Adding a dev service

Edit `dev-services.json` (or click the `docker · systemd` hint in the control center).
It is re-read every time the control center opens.

```json
{ "name": "postgres", "type": "docker",  "container": "postgres", "port": 5432 }
{ "name": "shop",     "type": "compose", "project": "shop" }
{ "name": "redis",    "type": "systemd", "unit": "valkey.service", "port": 6379 }
{ "name": "syncthing","type": "systemd", "unit": "syncthing.service", "user": true }
{ "name": "next dev", "type": "port",    "port": 3000, "label": "node" }
```

- `docker`: start/stop a container. `compose`: `docker compose -p <project> start/stop`.
- `systemd`: `systemctl [--user] start/stop`; system units ask for your password through
  polkit (the KDE polkit agent, started from `hyprland.lua`). Never sudo.
- `port`: a dev server you start yourself. Shown as running while the port listens; the
  button opens `http://localhost:<port>`.
- Optional on any entry: `port` (shown and opened), `label` (muted suffix).

## Bar and panel behavior

| Where | Action |
|---|---|
| Arch logo | app launcher (rofi; falls back to fuzzel/walker/wofi) |
| Workspaces | click to switch, scroll to move left/right |
| Focus pill | click start/pause 25-min Pomodoro, right-click reset |
| Clock | month calendar |
| Docker / ports pill | Docker popover / listening ports popover (✕ twice = SIGTERM, or `docker stop`) |
| `US/FR/AR` badge | next keyboard layout (`input:kb_layout` in hyprland.lua) |
| Volume icon | click mute, scroll ±5% |
| REC pill | stop the screen recording |
| Control button | control center (bell-off icon = Do not disturb) |
| Wi-Fi / Bluetooth tiles | left click toggle, right click opens nm-connection-editor / blueman |
| Output / Input | pick the audio device |
| Notification | click = default action, right click or ✕ = dismiss |

Night light follows a schedule (21:00 to 07:00, 4000K): change `from`, `until` and
`temperature` at the top of `services/NightLight.qml`. Clicking the tile overrides the
schedule until the next boundary.

## Keybinds (Hyprland, unchanged)

| Keys | Does |
|---|---|
| Super + Space | launcher |
| Ctrl + Super + V | clipboard history |
| Print | region screenshot to clipboard |
| Super + L | lock |
| Super + S | `magic` scratch workspace (the control center's Scratch uses `special:scratch`) |

To add one for the control center, e.g. Super + A:
`hl.bind(mainMod .. " + A", hl.dsp.exec_cmd("qs ipc call panels toggle control"))`.

## Dependencies

Arch packages:

- shell: `quickshell`, `inter-font`, `ttf-jetbrains-mono-nerd`
- bar data: `hyprland`, `pipewire` + `wireplumber`, `networkmanager`, `bluez`, `upower`, `docker`, `iproute2` (`ss`), `python`
- control center: `brightnessctl`, `hyprsunset`, `systemd` (`systemd-inhibit`), `polkit-kde-agent`,
  `nm-connection-editor`, `blueman`, `hyprlock`
- tools: `grim`, `slurp`, `wl-clipboard`, `wf-recorder`, `tesseract` + `tesseract-data-eng`
  (add more `tesseract-data-*` for other languages), `cliphist`, `rofi`, `kitty`, `libnotify`
- optional: `hypridle` (Caffeine's inhibitor is honored by it)

## Old configs

Waybar and SwayNC were removed from this repo; their systemd user units are disabled.
Backups of the last state (including uncommitted changes):
`~/.config/waybar.bak-20261212-202218`, `~/.config/swaync.bak-20261212-202218`,
`~/.config/hypr.bak-20261212-202218`. Git history has the committed versions.
