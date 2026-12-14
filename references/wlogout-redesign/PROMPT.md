# Task: restyle my wlogout power menu (Arch Linux, Hyprland)

Restyle my existing wlogout setup to match the mockups in this folder. This is a theme-and-layout job: wlogout itself stays. Do not replace it with another tool.

## Reference material (in this folder)

- `01-logout-screen.png`: the full screen as it should look (rendered at 2x; all values below are at 1x)
- `02-button-states.png`: default, hover/focus, and Shutdown hover/focus states
- `reference-html/*.html`: HTML/CSS source of both mockups. Use it for exact values. It is a visual spec, not code to ship. wlogout is styled with **GTK3 CSS**, which supports only a subset of web CSS (no flexbox, no `gap`, no `currentColor` inside SVG backgrounds).

## Step 0: inspect first (required)

1. Report back before you edit anything: the wlogout version; where my config lives (`~/.config/wlogout/layout` and `style.css`, or a dotfiles repo with symlinks); how wlogout is launched now (Hyprland keybind in `~/.config/hypr/*.conf`, a Waybar/bar button, a script); and which lock/idle tools I use (hyprlock, hypridle, swaylock…).
2. Back up `~/.config/wlogout` (`cp -a … …bak-$(date +%Y%m%d-%H%M%S)`), or create a branch if it's in git.
3. Keep my current button actions and keybinds unless they are broken. If you think one should change, tell me and ask.

## The design

**Window / background**
- Full-screen overlay: `rgba(11, 12, 15, 0.72)` over the live desktop, plus a compositor blur: add `layerrule = blur, logout_dialog` (and `ignorezero` if needed) to my Hyprland config. wlogout's layer namespace is `logout_dialog`; verify that on my version.
- No other text or decoration on screen. wlogout only renders buttons; don't try to fake extra widgets.

**Layout**
- ONE row of 5 buttons, centered horizontally and vertically: `-b 5`. (The current screen shows an empty 6th tile because the layout was 3 per row with 5 buttons. That is the bug being fixed.)
- Order, left to right: **Lock, Suspend, Logout, Reboot, Shutdown**. Remove any other entries (e.g. hibernate) only after telling me.
- Each button is a **148 × 148 px square** with 16 px between buttons, and **Shutdown sits 20 px further right** (36 px gap before it) so the irreversible action is set apart.
- wlogout stretches buttons to fill the space inside its margins, so fixed squares need computed margins. Write a launcher script (e.g. `~/.config/wlogout/launch.sh`) that:
  - reads the focused monitor's **logical** size from `hyprctl monitors -j` (width/height divided by `scale`, and swapped if `transform` is 90°/270°)
  - computes: `T = B = (H − 148) / 2` and `L = R = (W − (5×148 + 4×16 + 20)) / 2`
  - runs `wlogout -b 5 -c 16 -r 0 -T $T -B $B -L $L -R $R -p layer-shell` (plus `-n`/`--no-span` if I have several monitors, so it opens only on the focused one; check what my version supports)
  - toggles: if wlogout is already running, kill it and exit, so pressing the keybind again closes it
  - The extra 20 px before Shutdown: try `#shutdown { margin-left: 20px; }` in CSS. If that shrinks the Shutdown tile instead of moving it (GTK grid cells are equal width), drop the extra gap and use an even 16 px everywhere, and tell me which one you shipped.
- Point my existing launch keybind / bar button at the script.

**Buttons (GTK CSS)**
| State | Background | Border (1px) | Icon | Label |
|---|---|---|---|---|
| Default | `rgba(18, 20, 25, 0.88)` | `#23262E` | `#E7E9EE` | `#9AA1AC` |
| Hover / focus | `#1A1F29` | `#7FB2FF` | `#7FB2FF` | `#E7E9EE` |
| Shutdown hover / focus | `#1F1416` | `#FF7A7A` | `#FF7A7A` | `#E7E9EE` |

- Border radius 20px, no box-shadow, no outline (the border is the focus indicator). A short transition (~120 ms) on background, border and color.
- Label: **Inter**, 14px, weight 500, sitting about 14px below the icon. Install Inter only if it's missing, and ask before running pacman.
- Icons: 32 px, thin stroke (1.7 px at 24-unit viewBox, round caps/joins). Reproduce them from the `<path>` data in `reference-html/02-button-states.html` / `01-logout-screen.html`: lock, moon (suspend), door-with-arrow (logout), circular arrow (reboot), power. Save them as SVG files in `~/.config/wlogout/icons/`.
- GTK can't recolor SVG background images, so make **two files per icon**: `lock.svg` (stroke `#E7E9EE`) and `lock-active.svg` (stroke `#7FB2FF`); for shutdown, `shutdown-active.svg` uses `#FF7A7A`. Swap them with `button:hover, button:focus` per button id (`#lock`, `#suspend`, …), `background-size: 32px`, `background-repeat: no-repeat`, and a `background-position` that puts the icon above the label (e.g. `center 42%`). Tune the position so icon + label read as one centered group, as in the mockup.
- Lock is focused when the menu opens (wlogout focuses the first button), so `Enter` = lock. Keep `Esc` to close.

## Constraints

- Change only wlogout's config, the new launcher script, the Hyprland layer rule, and the keybind/bar line that launches it. Nothing else.
- No hard-coded monitor sizes, usernames or absolute home paths in the scripts (use `$HOME` / `$XDG_CONFIG_HOME`).
- All colors defined once at the top of `style.css` with `@define-color` and referenced everywhere after that.
- Don't test Suspend, Logout, Reboot or Shutdown by clicking them. Test layout, focus and hover only, and close the menu with Esc.

## Done when

1. You take a screenshot with the menu open (`grim`, or `hyprshot -m output`) and compare it with `01-logout-screen.png`: 5 squares in one centered row, the correct order, correct states while hovering/tabbing, blur visible.
2. It looks right on each of my monitors (and at my current scale factor).
3. You list every remaining visible difference from the mockup and say whether it's a GTK/wlogout limitation or something you can still fix.
4. You give me a short summary covering which files changed, how to launch the menu, and how to roll back.
