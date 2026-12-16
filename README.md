# Smart Home HMI — Qt 6 / QML / C++

A responsive smart home control center for wall panels, tablets, desktops and
phones. Dark and light themes, a token-based design system, vector icons and
purposeful motion. Eight screens: Home, Devices, Lighting, Climate, Security,
Energy, Scenes & Automations, Settings.

Screenshots: `docs/screenshots/redesigned/` (current) and
`docs/screenshots/original/` (before the redesign).

## Requirements

- Qt **6.5+** (uses `qt_add_qml_module`, `Shape`, `PathAngleArc`)
- CMake 3.21+
- C++17 compiler

## Build

```bash
mkdir build && cd build
cmake -DCMAKE_PREFIX_PATH=/path/to/Qt/6.5.x/gcc_64 ..
cmake --build .
./SmartHomeHMI
```

## Fonts

The UI uses the platform's system font (SF Pro on macOS, Segoe UI on Windows,
etc.) via `Theme.font`. `main.cpp` still registers any TTFs listed there if you
add them to `assets/fonts/`; point `Theme.font` at a family to use it.

## Layout modes

| Window width | Navigation | Content |
|---|---|---|
| ≥ 1100 px | Sidebar with labels | Up to 3 columns |
| 720–1099 px | Icon rail | 2 columns |
| < 720 px | Bottom bar + "More" sheet | 1 column, dialogs become bottom sheets |

## Design system

- `qml/Theme.qml` — tokens: colours (dark/light), type scale, 4-pt spacing,
  radii, icon sizes, motion durations/easing, breakpoints, °F/°C formatting.
  `Theme.reduceMotion` sets every duration to 0 and stops pulsing indicators.
- `qml/HomeStatus.qml` — read-only view-model derived from the controllers
  (room names, sensor summaries, scene activation). It never invents state.
- `qml/components/UiBus.qml` — navigation / toast / notification requests.
- Components: `Card`, `AppText`, `AppButton`, `IconButton`, `Icon` (vector),
  `Toggle`, `TouchSlider`, `Segmented`, `Chip`, `StatTile`, `DeviceTile`,
  `ThermostatDial`, `Sparkline`, `BarChart`, `ProgressRing`, `AppDialog`,
  `PinPad`, `LightDialog`, `ActivityList`, `EmptyState`, `ToastHost`,
  `ScreenPage`, `SectionHeader`, `StatusDot`.

Preferences (theme, reduced motion, temperature unit) persist via `QtCore.Settings`.

## Screenshots (developer tool)

```bash
./SmartHomeHMI --capture-plan docs/screenshots/capture-plan.json \
               --capture-dir docs/screenshots/redesigned
```

Each plan entry sets screen, window size, theme and an optional overlay
(`pin`, `light:<room>`, `notifications`, `more`). The tool also prints a layout
audit (truncated text, overlapping text, items overflowing the window).

## Project layout

```
SmartHomeHMI/
├── CMakeLists.txt
├── src/                      # C++ backend controllers (QML_ELEMENT singletons)
│   ├── main.cpp
│   ├── ClimateController.*   # current/target temp, mode, polled simulation
│   ├── LightingController.*  # per-room brightness/color-temp/on
│   ├── SecurityController.*  # arm/disarm, PIN, sensor model
│   ├── EnergyMonitor.*       # live kW, history, top consumers
│   ├── SceneManager.*        # active scene, scenes, automations (toggleable)
│   ├── DeviceModel.*         # QAbstractListModel for device feeds (unused by UI)
│   └── ScreenCapture.*       # dev tool: --capture-plan screenshots + layout audit
├── qml/
│   ├── Main.qml              # ApplicationWindow, adaptive navigation, StackView
│   ├── Theme.qml             # singleton — design tokens
│   ├── HomeStatus.qml        # singleton — derived view-model
│   ├── components/           # design-system components
│   ├── chrome/               # Sidebar/rail, BottomNav, TopBar, NotificationDrawer
│   └── screens/              # 8 top-level screens
└── assets/fonts/
```

## Architecture notes

- **State** lives in C++ singletons exposed to QML via `QML_ELEMENT` /
  `QML_SINGLETON`. QML binds directly to properties; user input writes back
  through setters that emit `*Changed` signals.
- **Models** (sensor list, motion log, top consumers) are
  `QAbstractListModel` subclasses exposed as QML model roles.
- **Controls never break their bindings**: `Toggle`, `TouchSlider`,
  `Segmented` and `ThermostatDial` emit requests and display whatever the
  controller reports back, so the UI can't show a state the backend rejected.
- **Touch targets** are 44 px minimum (see `Theme.touchMin`).
- **Motion**: shared durations/easing from `Theme`; page fade-and-rise,
  sliding nav and segment indicators, staggered card entrance, animated
  values/bars, dialog scale-in / bottom-sheet slide, toasts. All honour
  `Theme.reduceMotion`. Only live indicators loop (`StatusDot` pulse).
- **Shadows** (`MultiEffect`) are used only on overlays (dialogs, toasts).
- **Charts and icons** are `Shape` paths with the curve renderer (GPU, crisp
  at any scale).
- The thermostat dial is draggable; 270° maps to 50–90 °F.

## Running on embedded

For boot-to-Qt / EGLFS targets:

```bash
./SmartHomeHMI -platform eglfs
```

Set `QT_QPA_EGLFS_HIDECURSOR=1` for kiosk mode.
