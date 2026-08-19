# macOS-Inspired SwayNC Control Center Design

## Goal

Restyle the existing SwayNC 0.12.6 control center as a faithful, cool blue-gray interpretation of the macOS Control Center. The panel will prioritize interactive system controls, retain notifications below them, and use only native SwayNC widgets and state-aware button actions.

## Constraints

- Keep the control center at approximately 380 pixels wide and anchored at the top right.
- Use the installed SwayNC 0.12.6 schema and GTK CSS capabilities.
- Avoid persistent polling and custom GTK code.
- Use static Wi-Fi and Bluetooth labels with state-aware styling; SwayNC does not dynamically update button labels.
- Preserve popup notifications and keep notification history inside the control center.
- Treat compositor blur as optional because the compositor configuration is outside this repository.
- Preserve unrelated user changes in the working tree.

## Panel Structure

The control center is a single vertical panel with five regions:

1. **Connectivity controls**
   - A prominent button grid containing Wi-Fi and Bluetooth toggles.
   - Secondary buttons for settings and other useful launch actions.
   - A native Do Not Disturb control styled as a compact tile.
   - Checked Wi-Fi and Bluetooth buttons use the blue accent; inactive buttons use translucent gray.
2. **Display**
   - A native backlight slider configured for the detected `intel_backlight` device.
3. **Sound**
   - A native volume slider using SwayNC's PulseAudio-compatible widget, backed by the system's PipeWire/PulseAudio layer.
4. **Media**
   - A native MPRIS card with album art, track metadata, and playback controls.
5. **Notifications**
   - A compact section title and clear action followed by the scrollable notification list.

The widget order is connectivity, DND, backlight, volume, MPRIS, notification title, and notifications. CSS will visually compose the first widgets as a dashboard even though SwayNC lays widgets out vertically.

## Visual System

### Surfaces

- Outer panel: translucent cool blue-gray, 22–24 pixel radius, faint white border, and soft dark shadow.
- Module cards: lighter translucent blue-gray with 14–16 pixel radii and subtle inset highlights.
- Notifications: slightly quieter cards using the same surface family.
- Popup notifications: visually consistent glass cards without the dashboard composition.

The base opacity must remain high enough for legibility without compositor blur. If the active compositor supports layer blur, the user can add a rule for the SwayNC control-center layer as an optional follow-up.

### Color Roles

- Primary text: near-white with a cool tint.
- Secondary text: muted blue-gray.
- Active/accent: macOS-like medium blue.
- Hover: a modest increase in surface brightness.
- Critical: warm red used only for urgency and destructive states.
- Borders: low-opacity white.

### Typography and Icons

Use a proportional UI font when available and retain Nerd Font symbols for compact control icons. Primary labels are semibold; metadata and notification bodies are smaller and lower contrast. The design avoids the current strongly monospaced appearance.

## Interaction Design

- Wi-Fi is a SwayNC toggle action. Its update command reads `nmcli radio wifi`; its command enables or disables Wi-Fi based on `SWAYNC_TOGGLE_STATE`.
- Bluetooth is a SwayNC toggle action. Its update command reads the controller's powered state; its command powers Bluetooth on or off.
- Toggle state refreshes whenever the control center becomes visible. No background polling is introduced.
- DND uses the native SwayNC switch.
- Backlight, volume, and MPRIS use native widgets.
- Settings buttons open existing system tools such as `nm-connection-editor`, `blueman-manager`, or `nwg-look`.
- Every interactive element has distinct hover, checked, active, focus, and disabled styling.

## Failure Behavior

- If Wi-Fi or Bluetooth hardware is unavailable, its update command returns false and the tile remains inactive.
- If no MPRIS source exists, the media widget autohides so it does not leave a large empty card.
- If brightness permissions are insufficient, validation reports the failure without applying workarounds outside this repository.
- If compositor blur is unavailable, panel opacity and contrast preserve readability.
- Invalid JSON or CSS prevents handoff until corrected.

## Files in Scope

- `swaync/config.json`: widget order, native widget configuration, state-aware actions, and panel dimensions.
- `swaync/style.css`: imports and shared visual tokens.
- `swaync/themes/nova-dark/central_control.css`: control center, widgets, sliders, media, and notification history styling.
- `swaync/themes/nova-dark/notifications.css`: popup notification styling.
- `swaync/colors/one-dark.css`: retained unless replacing its role with theme-local color tokens is cleaner during implementation.

No compositor files or unrelated Waybar files are in scope.

## Verification

1. Validate `swaync/config.json` against `/etc/xdg/swaync/configSchema.json`.
2. Start an isolated SwayNC process with the candidate config and stylesheet and check for JSON, schema, GTK CSS, and runtime warnings.
3. Verify Wi-Fi and Bluetooth update commands return valid boolean output.
4. Verify volume and brightness getter/setter behavior without making broad system changes.
5. Check MPRIS behavior with and without a player.
6. Send representative empty, normal, grouped, critical, image, and action notifications.
7. Inspect the 380-pixel panel for spacing, clipping, scroll behavior, readable contrast, and consistent states.
8. Confirm that only intended SwayNC and documentation files changed.

## Acceptance Criteria

- The panel closely follows the selected asymmetric macOS Control Center composition within SwayNC's native layout limits.
- Wi-Fi and Bluetooth visibly represent current on/off state and toggle correctly.
- Brightness, volume, media, DND, and notifications remain functional.
- The panel is readable with transparency alone and benefits from compositor blur when configured externally.
- SwayNC loads the configuration and CSS without errors.
- Existing unrelated working-tree changes remain untouched.
