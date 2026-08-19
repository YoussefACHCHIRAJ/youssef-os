# macOS-Inspired SwayNC Control Center Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a cool blue-gray, macOS-inspired SwayNC dashboard with state-aware connectivity toggles, native system sliders, media controls, and notifications.

**Architecture:** Use only SwayNC 0.12.6 native widgets and GTK CSS. `config.json` owns widget ordering and system commands; `style.css` owns shared tokens; the two theme files separately own control-center and popup-notification presentation.

**Tech Stack:** SwayNC 0.12.6, GTK CSS, JSON, `nmcli`, `bluetoothctl`, PulseAudio/PipeWire, Linux backlight sysfs, MPRIS

---

## File Map

- Modify `swaync/config.json`: panel geometry, widget order, widget settings, and state-aware actions.
- Modify `swaync/style.css`: shared color tokens, typography, reset, and imports.
- Modify `swaync/themes/nova-dark/central_control.css`: dashboard cards, sliders, media, notification history, and interaction states.
- Modify `swaync/themes/nova-dark/notifications.css`: floating notification surfaces and actions.
- Retain `swaync/colors/one-dark.css`: existing palette remains available but the new semantic glass tokens take precedence.

### Task 1: Configure the Native Dashboard Widgets

**Files:**
- Modify: `swaync/config.json`

- [ ] **Step 1: Capture the current configuration baseline**

Run:

```bash
jq empty swaync/config.json
```

Expected: exit status 0.

- [ ] **Step 2: Add the dashboard widget order and state-aware controls**

Set the widget list to:

```json
[
  "buttons-grid",
  "dnd",
  "backlight",
  "volume",
  "mpris",
  "title",
  "notifications"
]
```

Configure the important widget entries as follows:

```json
{
  "notifications": { "vexpand": true },
  "backlight": {
    "label": "󰃠",
    "device": "intel_backlight",
    "subsystem": "backlight",
    "min": 1
  },
  "volume": {
    "label": "󰕾",
    "show-per-app": false
  },
  "mpris": {
    "autohide": true,
    "show-album-art": "always",
    "loop-carousel": false
  },
  "buttons-grid": {
    "buttons-per-row": 2,
    "actions": [
      {
        "label": "  Wi-Fi",
        "type": "toggle",
        "active": false,
        "command": "sh -c 'if [ \"$SWAYNC_TOGGLE_STATE\" = true ]; then nmcli radio wifi on; else nmcli radio wifi off; fi'",
        "update-command": "sh -c '[ \"$(nmcli radio wifi 2>/dev/null)\" = enabled ] && echo true || echo false'"
      },
      {
        "label": "󰂯  Bluetooth",
        "type": "toggle",
        "active": false,
        "command": "sh -c 'if [ \"$SWAYNC_TOGGLE_STATE\" = true ]; then bluetoothctl power on; else bluetoothctl power off; fi'",
        "update-command": "sh -c 'bluetoothctl show 2>/dev/null | grep -q \"Powered: yes\" && echo true || echo false'"
      },
      {
        "label": "󰒓  Network",
        "command": "nm-connection-editor"
      },
      {
        "label": "󰏘  Appearance",
        "command": "nwg-look"
      }
    ]
  }
}
```

- [ ] **Step 3: Validate JSON structure and required widgets**

Run:

```bash
jq -e '.widgets == ["buttons-grid","dnd","backlight","volume","mpris","title","notifications"] and .["widget-config"].backlight.device == "intel_backlight" and (.["widget-config"]["buttons-grid"].actions | length == 4)' swaync/config.json
```

Expected: `true` and exit status 0.

- [ ] **Step 4: Verify toggle state commands**

Run:

```bash
sh -c '[ "$(nmcli radio wifi 2>/dev/null)" = enabled ] && echo true || echo false'
sh -c 'bluetoothctl show 2>/dev/null | grep -q "Powered: yes" && echo true || echo false'
```

Expected: each command prints exactly `true` or `false`.

- [ ] **Step 5: Commit the widget configuration**

```bash
git add swaync/config.json
git commit -m "feat: configure swaync control dashboard"
```

### Task 2: Define the Glass Theme Foundation

**Files:**
- Modify: `swaync/style.css`

- [ ] **Step 1: Replace ambiguous legacy tokens with semantic glass tokens**

Define these shared colors after the existing palette import:

```css
@define-color cc_bg rgba(112, 145, 169, 0.82);
@define-color module_bg rgba(220, 235, 244, 0.24);
@define-color module_hover rgba(235, 245, 250, 0.34);
@define-color module_active #1687e0;
@define-color text_primary #f6fbff;
@define-color text_secondary rgba(233, 243, 249, 0.72);
@define-color hairline rgba(255, 255, 255, 0.22);
@define-color critical #ff6b6b;
```

Use a proportional-first font stack and a controlled reset:

```css
* {
  all: unset;
  color: @text_primary;
  font-family: "Inter", "Noto Sans", "JetBrainsMono Nerd Font Propo";
  font-size: 14px;
  transition: 180ms ease;
}

.blank-window { background: transparent; }
```

- [ ] **Step 2: Keep imports focused by responsibility**

Use this import order:

```css
@import "colors/one-dark.css";
@import "themes/nova-dark/notifications.css";
@import "themes/nova-dark/central_control.css";
```

- [ ] **Step 3: Check the stylesheet for obsolete token references**

Run:

```bash
rg '@background|@selected|@hover|@urgent|@text\b' swaync/style.css swaync/themes/nova-dark
```

Expected after Task 4: no output. During this task, output in the imported files is expected and identifies the selectors Task 3 and Task 4 must replace.

- [ ] **Step 4: Commit the theme foundation**

```bash
git add swaync/style.css
git commit -m "style: define swaync glass theme tokens"
```

### Task 3: Build the Control Center Composition

**Files:**
- Modify: `swaync/themes/nova-dark/central_control.css`

- [ ] **Step 1: Style the outer panel and dashboard modules**

Use the following core geometry:

```css
.control-center {
  background: @cc_bg;
  border: 1px solid @hairline;
  border-radius: 24px;
  box-shadow: 0 18px 48px rgba(8, 18, 28, 0.45);
  margin: 12px;
  padding: 12px;
}

.widget-buttons-grid,
.widget-dnd,
.widget-backlight,
.widget-volume,
.widget-mpris-player,
.control-center .notification-row .notification-background {
  background: @module_bg;
  border: 1px solid @hairline;
  border-radius: 16px;
  box-shadow: inset 0 1px rgba(255, 255, 255, 0.12);
}
```

- [ ] **Step 2: Style the two-column connectivity grid and states**

```css
.widget-buttons-grid { padding: 5px; margin: 0 0 9px; }
.widget-buttons-grid > flowbox > flowboxchild > button {
  min-height: 54px;
  margin: 4px;
  padding: 10px 12px;
  border-radius: 13px;
  background: rgba(225, 239, 247, 0.12);
}
.widget-buttons-grid > flowbox > flowboxchild > button:hover { background: @module_hover; }
.widget-buttons-grid > flowbox > flowboxchild > button.toggle:checked { background: @module_active; }
```

- [ ] **Step 3: Style DND, sliders, and their focus states**

```css
.widget-dnd,
.widget-backlight,
.widget-volume { margin: 0 0 9px; padding: 12px; }

scale trough {
  min-height: 10px;
  border-radius: 999px;
  background: rgba(35, 60, 79, 0.28);
}
scale highlight {
  min-height: 10px;
  border-radius: 999px;
  background: @text_primary;
}
scale slider {
  min-width: 22px;
  min-height: 22px;
  margin: -6px;
  border-radius: 999px;
  background: @text_primary;
  box-shadow: 0 2px 6px rgba(8, 18, 28, 0.34);
}
```

- [ ] **Step 4: Style MPRIS and notification history**

```css
.widget-mpris { margin: 0 0 9px; }
.widget-mpris-player { padding: 10px; }
.widget-mpris-album-art { min-width: 48px; min-height: 48px; border-radius: 10px; }
.widget-mpris-title { font-weight: 700; font-size: 0.94rem; }
.widget-mpris-subtitle { color: @text_secondary; font-size: 0.8rem; }
.control-center .notification-row .notification-background { margin: 0 0 6px; padding: 5px; }
.control-center .notification-row .notification-background .notification.critical {
  border-left: 3px solid @critical;
}
.control-center .notification-action {
  background: rgba(225, 239, 247, 0.14);
  border-radius: 12px;
  margin: 5px;
}
.control-center .notification-action:hover { background: @module_active; }
```

- [ ] **Step 5: Check selector coverage**

Run:

```bash
rg -n 'widget-buttons-grid|widget-dnd|widget-backlight|widget-volume|widget-mpris|notification-row|widget-title' swaync/themes/nova-dark/central_control.css
```

Expected: at least one selector for every listed widget class.

- [ ] **Step 6: Commit the control-center composition**

```bash
git add swaync/themes/nova-dark/central_control.css
git commit -m "style: compose macOS-inspired swaync dashboard"
```

### Task 4: Restyle Floating Notifications

**Files:**
- Modify: `swaync/themes/nova-dark/notifications.css`

- [ ] **Step 1: Apply the shared glass surface**

```css
.floating-notifications.background .notification-row .notification-background {
  background: rgba(112, 145, 169, 0.88);
  border: 1px solid @hairline;
  border-radius: 20px;
  box-shadow: 0 12px 34px rgba(8, 18, 28, 0.42);
  margin: 12px;
  padding: 0;
}
```

- [ ] **Step 2: Style content, close buttons, urgency, progress, and actions**

```css
.floating-notifications .notification { padding: 6px; }
.floating-notifications .notification-content { margin: 12px; }
.floating-notifications .notification.critical { border-left: 3px solid @critical; }
.floating-notifications .summary { font-weight: 700; font-size: 0.96rem; }
.floating-notifications .body { color: @text_secondary; font-size: 0.86rem; }
.floating-notifications .notification-action {
  margin: 5px;
  border-radius: 12px;
  background: @module_bg;
}
.floating-notifications .notification-action:hover { background: @module_active; }
.floating-notifications .close-button { margin: 6px; padding: 4px; border-radius: 999px; }
.floating-notifications .close-button:hover { background: @module_active; }
.floating-notifications progress { background: @module_active; }
```

- [ ] **Step 3: Confirm all legacy tokens are gone**

Run:

```bash
rg '@background|@selected|@hover|@urgent|@text\b' swaync/style.css swaync/themes/nova-dark
```

Expected: no output.

- [ ] **Step 4: Commit popup notification styling**

```bash
git add swaync/themes/nova-dark/notifications.css
git commit -m "style: match swaync notifications to glass theme"
```

### Task 5: Validate and Visually Inspect

**Files:**
- Verify: `swaync/config.json`
- Verify: `swaync/style.css`
- Verify: `swaync/themes/nova-dark/central_control.css`
- Verify: `swaync/themes/nova-dark/notifications.css`

- [ ] **Step 1: Validate JSON and schema-relevant values**

Run:

```bash
jq empty swaync/config.json
jq -e '.["control-center-width"] == 380 and .["widget-config"].backlight.device == "intel_backlight"' swaync/config.json
```

Expected: both commands exit 0; the second prints `true`.

- [ ] **Step 2: Launch SwayNC with the candidate files**

Run in a graphical session:

```bash
swaync --config swaync/config.json --style swaync/style.css
```

Expected: SwayNC starts without JSON, unknown-property, or GTK CSS parse errors.

- [ ] **Step 3: Exercise representative notifications**

Run:

```bash
notify-send "Control Center" "Normal notification preview"
notify-send -u critical "Control Center" "Critical notification preview"
notify-send -A open=Open "Control Center" "Notification action preview"
```

Expected: popup and history cards are readable, critical urgency is red, and the action button is visible.

- [ ] **Step 4: Inspect the panel at 380 pixels**

Open the panel with `swaync-client -t -sw`. Confirm control spacing, checked-state contrast, slider reachability, MPRIS autohide, notification scrolling, and absence of clipping.

- [ ] **Step 5: Run final static checks**

```bash
git diff --check
jq empty swaync/config.json
rg '@background|@selected|@hover|@urgent|@text\b' swaync/style.css swaync/themes/nova-dark
git status --short
```

Expected: no whitespace errors, valid JSON, no legacy token output, and only intended SwayNC files plus pre-existing user changes listed.

- [ ] **Step 6: Commit verification fixes, if any**

```bash
git add swaync/config.json swaync/style.css swaync/themes/nova-dark/central_control.css swaync/themes/nova-dark/notifications.css
git commit -m "fix: validate swaync control center theme"
```
